"""Replay synthetic seed workflows on the isolated local HR demo."""
import argparse
from datetime import date, datetime, timedelta
from getpass import getpass
import json
import os
from pathlib import Path
import re
import subprocess
from urllib.error import HTTPError
from urllib.request import ProxyHandler, Request, build_opener


ROLES = {
    "rd": ("b0qard", "seed_rd_operator"),
    "producer": ("b0qaprod", "seed_production_operator"),
    "reviewer": ("b0qaprodrev", "seed_production_reviewer"),
    "processor": ("b0qaprocess", "seed_processing_operator"),
    "tester": ("b0qaquality", "seed_quality_operator"),
    "qa": ("b0qaqualityrev", "seed_quality_reviewer"),
    "warehouse": ("b0qawh", "seed_warehouse_operator"),
    "manager": ("b0qawhmgr", "seed_warehouse_manager"),
    "dispatcher": ("b0qadispatch", "seed_business_dispatcher"),
    "viewer": ("b0demo", "seed_demo_viewer"),
}
SCHEMA = os.getenv("SEED_HR_DEMO_SCHEMA", "seed_hr_demo")
if SCHEMA not in {"seed_hr_demo", "seed_hr_demo_verify"}:
    raise SystemExit("Only the two isolated HR demo schemas are supported")


def sql(statement):
    command = [os.getenv("SEED_MYSQL_BIN", "mysql"), "--no-defaults", "--protocol=TCP",
               "-h", "127.0.0.1", "-P", "43306", "-u", os.getenv("SEED_MYSQL_USER", "root"),
               "--default-character-set=utf8mb4", "--batch", "--skip-column-names", SCHEMA]
    env = dict(os.environ, MYSQL_PWD=os.getenv("SEED_MYSQL_PASSWORD", ""))
    return subprocess.check_output(command, input=statement.encode(), env=env).decode().strip().splitlines()


def request(url, method="GET", data=None, token=None, key=None):
    headers = {"tenant-id": "1"}
    if token:
        headers["Authorization"] = "Bearer " + token
    if data is not None:
        headers["Content-Type"] = "text/plain; charset=utf-8" if isinstance(data, bytes) else "application/json"
    if key:
        headers["Idempotency-Key"] = key
    body = data if data is None or isinstance(data, bytes) else json.dumps(data).encode()
    req = Request(url, method=method, data=body, headers=headers)
    try:
        response = build_opener(ProxyHandler({})).open(req, timeout=85)
    except HTTPError as exc:
        response = exc
    with response:
        return response.status, json.load(response)


def api(token, endpoint, data=None, *, method=None, key=None, expected=0):
    method = method or ("GET" if data is None else "POST")
    status, result = request("http://127.0.0.1:48180/admin-api/" + endpoint,
                             method, data, token, key)
    if status != 200 or result.get("code") != expected:
        raise RuntimeError(f"{method} {endpoint}: HTTP {status}, {result.get('code')} {result.get('msg')}")
    return result.get("data")


def single(rows, label):
    if len(rows) != 1:
        raise RuntimeError(f"Expected one {label}; found {len(rows)}")
    return rows[0].split("\t")


def version(table, row_id):
    return int(single(sql(f"SELECT version FROM {table} WHERE tenant_id=1 AND id={int(row_id)}"), table)[0])


def workflow(tokens, dept, code, stage):
    def call(role, endpoint, data=None, *, step=None, method=None, expected=0):
        return api(tokens[role], "seed/" + endpoint, data, method=method,
                   key=f"{code}-{step}".lower() if step else None, expected=expected)

    def find(table, field, value):
        rows = sql(f"SELECT id FROM {table} WHERE tenant_id=1 AND {field}='{value}'")
        return single(rows, value)[0] if rows else None

    def get_or_create(table, field, suffix, role, endpoint, data):
        return find(table, field, f"{code}-{suffix}") or call(role, endpoint, data, step=suffix)

    def claim(role, action, biz_type, biz_id):
        fields = single(sql(
            f"SELECT id,version,status FROM seed_task WHERE tenant_id=1 AND biz_type='{biz_type}' "
            f"AND biz_id={int(biz_id)} AND action='{action}' AND status IN ('OPEN','CLAIMED')"), action)
        task, task_version, status = fields
        if status == "OPEN":
            call(role, f"tasks/{task}/claim", {"expectedVersion": int(task_version)})
        return {"taskId": task, "taskVersion": version("seed_task", task)}

    today = date.today()
    start, harvest_day = str(today - timedelta(days=120)), str(today - timedelta(days=2))
    minute = harvest_day + "T08:30:00"
    variety = get_or_create("seed_variety", "code", "VAR", "rd", "varieties",
                            {"code": code+"-VAR", "name": "【模拟】丰禾玉米试制1号", "crop": "玉米"})
    if version("seed_variety", variety) == 0:
        call("rd", f"varieties/{variety}/activate", {"expectedVersion": 0}, step="activate-variety")
    site = get_or_create("seed_site", "code", "SITE", "reviewer", "sites",
                         {"code": code+"-SITE", "name": "【模拟】河西试制基地三号田", "address": "演示地块，不对应真实地址"})
    warehouse = get_or_create("seed_warehouse", "code", "WH", "manager", "warehouses",
                              {"code": code+"-WH", "name": "【模拟】成品周转库A区", "address": "演示库区"})
    standard = get_or_create("seed_quality_standard", "code", "QS", "qa", "standards",
                             {"code": code+"-QS", "name": "【模拟】玉米试制批内控样例", "crop": "玉米",
                              "revision": 1, "sourceRef": "合成验收阈值，非国家或企业标准", "effectiveDate": start,
                              "items": [{"code": "GERMINATION", "name": "发芽率", "unit": "%", "min": "90", "max": "100", "required": True},
                                        {"code": "MOISTURE", "name": "水分", "unit": "%", "min": "0", "max": "13", "required": True}]})
    if version("seed_quality_standard", standard) == 0:
        call("qa", f"standards/{standard}/activate", {"expectedVersion": 0}, step="activate-standard")
    plan_body = {"planNo": code+"-PLAN", "varietyId": variety, "siteId": site,
                 "quantity": "1000", "startDate": start, "endDate": harvest_day}
    plan = get_or_create("seed_production_plan", "plan_no", "PLAN", "producer", "plans", plan_body)
    state = single(sql(f"SELECT status FROM seed_production_plan WHERE tenant_id=1 AND id={int(plan)}"), "plan")[0]
    if stage == "draft":
        return
    if state == "DRAFT":
        if version("seed_production_plan", plan) == 0:
            call("producer", f"plans/{plan}", {"expectedVersion": 0, "plan": dict(plan_body, quantity="1020")},
                 step="edit-plan", method="PUT")
        call("producer", f"plans/{plan}/submit",
             {"expectedVersion": version("seed_production_plan", plan), "reviewerDeptId": dept["reviewer"]},
             step="submit-plan")
        state = "PENDING_REVIEW"
    if stage == "pending":
        return
    if state == "PENDING_REVIEW":
        call("reviewer", f"plans/{plan}/review",
             dict(claim("reviewer", "plan:review", "plan", plan), expectedVersion=version("seed_production_plan", plan),
                  decision="approve", reason="模拟验收：确认试制数量和地块"), step="approve-plan")
    if stage == "claim":
        return
    batch = find("seed_production_batch", "batch_no", code+"-HARVEST")
    if not batch:
        batch = call("producer", f"plans/{plan}/harvest",
                     dict(claim("producer", "harvest:complete", "plan", plan),
                          expectedVersion=version("seed_production_plan", plan), batchNo=code+"-HARVEST",
                          quantity="1000", harvestDate=harvest_day, processingDeptId=dept["processor"],
                          fieldRecords=[{"recordType": "巡田", "occurredAt": minute, "description": "模拟：三号田核对成熟度及混杂株，无明显异常"},
                                        {"recordType": "收获", "occurredAt": harvest_day+"T15:30:00", "description": "模拟：分区收获后称重1000千克，批次分装并贴签"}]),
                     step="harvest")
    if stage == "raw":
        return
    processed = find("seed_processing_batch", "batch_no", code+"-PROCESS")
    if not processed:
        processed = call("processor", f"production-batches/{batch}/process",
                         dict(claim("processor", "processing:complete", "production_batch", batch),
                              expectedVersion=version("seed_production_batch", batch), batchNo=code+"-PROCESS",
                              input="1000", output="960", loss="40", lossReason="模拟：筛除破粒和杂质",
                              packageSpec="20千克/袋，共48袋", qualityDeptId=dept["tester"]), step="process")
    report = find("seed_quality_report", "report_no", code+"-REPORT")
    if stage == "processing":
        if not report:
            claim("tester", "report:submit", "processing_batch", processed)
        return
    if not report:
        sampled = call("tester", f"standards/{standard}")["items"]
        report = call("tester", f"processing-batches/{processed}/reports",
                      dict(claim("tester", "report:submit", "processing_batch", processed),
                           expectedVersion=version("seed_processing_batch", processed), standardId=standard,
                           reportNo=code+"-REPORT", sampleNo=code+"-SAMPLE",
                           testedAt=datetime.now().isoformat(timespec="seconds"),
                           reviewerDeptId=dept["qa"],
                           items=[{"standardItemId": item["id"], "value":
                                   {"GERMINATION": "84" if stage in ("failed", "retest") else "95", "MOISTURE": "12.2"}[item["metric_code"]],
                                   "unit": "%"} for item in sampled]), step="report")
    if stage == "review":
        return
    if stage in ("failed", "retest"):
        exceptions = sql(f"SELECT id FROM seed_quality_exception WHERE tenant_id=1 AND report_id={int(report)}")
        if not exceptions:
            call("qa", f"reports/{report}/review",
                 dict(claim("qa", "report:review", "report", report), expectedVersion=version("seed_quality_report", report),
                      decision="reject", reason="模拟：发芽率84%，低于演示阈值90%", nextDeptId=dept["tester"]), step="reject")
            exceptions = sql(f"SELECT id FROM seed_quality_exception WHERE tenant_id=1 AND report_id={int(report)}")
        if stage == "retest":
            exception = single(exceptions, "quality exception")[0]
            state = single(sql(f"SELECT status FROM seed_quality_exception WHERE tenant_id=1 AND id={int(exception)}"), "exception")[0]
            if state == "OPEN":
                call("tester", f"exceptions/{exception}/handle",
                     dict(claim("tester", "exception:handle", "exception", exception),
                          expectedVersion=version("seed_quality_exception", exception),
                          disposition="模拟：隔离原批次，复核取样记录并安排重新取样", reviewerDeptId=dept["qa"]), step="handle")
                state = "HANDLED"
            if state == "HANDLED":
                call("qa", f"exceptions/{exception}/decide",
                     dict(claim("qa", "exception:decide", "exception", exception),
                          expectedVersion=version("seed_quality_exception", exception),
                          decision="retest", reason="模拟：同意重新取样，复检前保持隔离", qualityDeptId=dept["tester"]), step="retest")
        return
    released = sql(f"SELECT id FROM seed_quality_release WHERE tenant_id=1 AND report_id={int(report)}")
    if not released:
        call("qa", f"reports/{report}/review",
             dict(claim("qa", "report:review", "report", report), expectedVersion=version("seed_quality_report", report),
                  decision="approve", reason="模拟验收：两项检测达到本场景的模拟阈值", nextDeptId=dept["warehouse"]),
             step="release")
        released = sql(f"SELECT id FROM seed_quality_release WHERE tenant_id=1 AND report_id={int(report)}")
    release = single(released, "release")[0]
    if stage == "receipt":
        return
    receipt = find("seed_receipt", "receipt_no", code+"-RECEIPT")
    if not receipt:
        receipt = call("warehouse", f"releases/{release}/receipts",
                       dict(claim("warehouse", "receipt:confirm", "release", release),
                            expectedVersion=version("seed_quality_release", release),
                            warehouseId=warehouse, receiptNo=code+"-RECEIPT", qty="960"), step="receipt")
    get_or_create("seed_production_plan", "plan_no", "DRAFT", "producer", "plans",
                  dict(plan_body, planNo=code+"-DRAFT", quantity="600"))
    call("viewer", f"plans/{plan}")
    trace = call("viewer", f"trace/{batch}?type=production")
    levels = sorted({row["resource"] for row in trace["nodes"]})
    print(f"{code}: plan={plan} harvest={batch} processed={processed} report={report} release={release} receipt={receipt}; trace={levels}")
    balance = single(sql(f"SELECT on_hand FROM seed_inventory_lot WHERE tenant_id=1 AND warehouse_id={int(warehouse)} "
                         f"AND processing_batch_id={int(processed)}"), "inventory balance")[0]
    if float(balance) != 960:
        raise RuntimeError(f"Expected 960 kg in demo inventory; got {balance}")
    call("viewer", "plans", dict(plan_body, planNo=code+"-DENIED"), step="denied", expected=403)
    print(f"Inventory {balance} kg; viewer write returned 403")


def check_assistant(tokens, code, ask_model):
    from uuid import uuid4
    attempt = uuid4().hex[:16]
    token = tokens["viewer"]
    url = "seed/assistant/sessions"
    session = api(token, url, {"text": f"【模拟验收临时草稿】{code}"},
                  key=f"{code}-{attempt}-assistant-check")
    endpoint = f"{url}/{session['id']}"
    session_version = session["version"]
    try:
        api(token, endpoint)
        updated = api(token, endpoint, {"text": f"【模拟验收临时草稿】{code} 已编辑", "version": session_version},
                      method="PUT", key=f"{code}-{attempt}-assistant-edit")
        session_version = updated["version"]
        api(token, endpoint)
    finally:
        api(token, f"{endpoint}?version={session_version}", method="DELETE", key=f"{code}-{attempt}-assistant-delete")
    api(token, endpoint, expected=404)
    print("Assistant draft create/read/update/delete verified")
    if ask_model:
        status, result = request("http://127.0.0.1:48181/d0-rag-api/business-analysis", "POST",
                                 {"scenario": "production", "question": f"查找 {code}-PLAN，摘要计划与已授权批次，列出记录来源。"}, token)
        print(f"Local AI business analysis HTTP {status}; response fields: {sorted(result)}")
        if status != 200:
            raise RuntimeError(result.get("error", "Business analysis failed"))


def prepare_knowledge(password):
    token = api(None, "system/auth/login", {"username": "hrknowledge", "password": password})["accessToken"]
    base = "http://127.0.0.1:48181/d0-rag-api/libraries"

    def rag(path, data=None):
        status, result = request(base + path, "GET" if data is None else "POST", data, token)
        if status not in (200, 201):
            raise RuntimeError(f"Knowledge {path}: HTTP {status} {result.get('error','')}")
        return result

    name = "【模拟】种业岗位与批次记录"
    existing = [library for library in rag("") if library["name"] == name]
    library = existing[0] if existing else rag("", {"name": name, "category": "生产经营",
                                                    "description": "合成试制资料与岗位操作说明"})
    path = f"/{library['id']}"
    filename = "HRDEMO-seed-workflow.txt"
    if not any(document["name"] == filename for document in rag(path + "/documents")):
        content = ("本资料为模拟种业演示资料，非企业记录或国家标准。\n"
                   "丰禾玉米试制1号在河西试制基地三号田展示生产与追溯闭环。"
                   "演示批 HRDEMO-01-HARVEST 收获1000千克，筛选后净产出960千克，损耗40千克。"
                   "HRDEMO-01-SAMPLE 的模拟发芽率为95%，含水率12.2%。"
                   "演示阈值为发芽率不低于90%、水分不高于13%。"
                   "不合格批先隔离，复核留样和设备记录，再由不同复核人决定重取样复检。"
                   "放行后核对批号、仓位和数量，入库960千克，包装20千克每袋，共48袋。"
                   "研发记录保存品种与田间记录；生产确认任务归属；质量独立审核；仓储只接收已放行批次。")
        rag(path + "/documents?name=" + filename, content.encode("utf-8"))
    rag(path + "/sharing", {"scope": "TENANT"})
    print("Shared synthetic knowledge asset indexed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--backup", type=Path, required=True, help="Existing local seed_b0_dev backup")
    parser.add_argument("--accounts", type=Path, help="Optional JSON mapping of role aliases to existing usernames")
    parser.add_argument("--credentials", type=Path, help="Optional local TSV file of existing credentials; otherwise prompt")
    parser.add_argument("--extend", action="store_true", help="Add only missing HRDEMO-08 through 10 to a ready isolated demo")
    parser.add_argument("--ask-model", action="store_true", help="Check local business analysis after fixture replay")
    args = parser.parse_args()
    if not args.backup.is_file() or not args.backup.stat().st_size or sql("SELECT DATABASE(),@@port") != [f"{SCHEMA}\t43306"]:
        raise SystemExit(f"A backup and the local {SCHEMA} database on port 43306 are required")
    if sql("SELECT phase FROM seed_hr_demo_install WHERE id=1") != (["ready"] if args.extend else ["preparing"]):
        raise SystemExit("Demo fixtures only run while the isolated instance is being prepared")
    overrides = json.loads(args.accounts.read_text(encoding="utf-8")) if args.accounts else {}
    secrets = dict(line.split("\t", 1) for line in args.credentials.read_text(encoding="utf-8").splitlines()
                   if "\t" in line) if args.credentials else {}
    tokens, dept = {}, {}
    for alias, (default_name, role) in ROLES.items():
        name = overrides.get(alias, default_name)
        if not re.fullmatch("[a-zA-Z0-9]{4,30}", name):
            raise SystemExit("Invalid username for " + alias)
        password = secrets.get(name) or os.getenv("SEED_HR_DEMO_PASSWORD") or getpass(f"Password for {name}: ")
        token = api(None, "system/auth/login", {"username": name, "password": password})["accessToken"]
        account = api(token, "system/auth/get-permission-info")
        if account["roles"] != [role]:
            raise RuntimeError(f"{name} needs the sole existing role {role}")
        user_id = int(account["user"]["id"])
        dept[alias] = int(single(sql(f"SELECT dept_id FROM system_users WHERE tenant_id=1 AND id={user_id} "
                                     f"AND username='{name}' AND deleted=0 AND status=0"), name)[0])
        tokens[alias] = token
    if not (dept["producer"] == dept["reviewer"] == dept["processor"] == dept["viewer"]
            and dept["tester"] == dept["qa"] and dept["warehouse"] == dept["manager"]):
        raise RuntimeError("Set up compatible existing roles and departments without moving existing users")
    routes = [
        ("producer", "plan:submit", "plan:review", "reviewer"),
        ("reviewer", "plan:review", "harvest:complete", "producer"),
        ("producer", "harvest:complete", "processing:complete", "processor"),
        ("processor", "processing:complete", "report:submit", "tester"),
        ("tester", "report:submit", "report:review", "qa"),
        ("qa", "report:review", "receipt:confirm", "warehouse"),
        ("qa", "report:review", "exception:handle", "tester"),
        ("tester", "exception:handle", "exception:decide", "qa"),
        ("qa", "exception:decide", "report:submit", "tester"),
    ]
    values = []
    for source, action, target_action, target in routes:
        exact = (f"tenant_id=1 AND source_dept_id={dept[source]} AND initiating_action='{action}' "
                 f"AND target_action='{target_action}' AND target_dept_id={dept[target]}")
        existing = sql("SELECT enabled FROM seed_department_route WHERE " + exact)
        if existing == ["0"]:
            raise RuntimeError(f"Existing route {action} → {target_action} is disabled")
        if not existing:
            values.append(f"(1,{dept[source]},'{action}','{target_action}',{dept[target]},1)")
    if args.extend and values:
        raise RuntimeError("Existing demo routes incomplete; extension stopped without changing routes")
    if values:
        sql("INSERT INTO seed_department_route (tenant_id,source_dept_id,initiating_action,target_action,target_dept_id,enabled) VALUES " + ",".join(values))
    if args.extend:
        for number, stage in ((8, "raw"), (9, "review"), (10, "draft")):
            code = f"HRDEMO-{number:02d}"
            if sql(f"SELECT id FROM seed_production_plan WHERE tenant_id=1 AND plan_no='{code}-PLAN'"):
                print(f"{code}: existing plan preserved; verify scenario manually")
                continue
            workflow(tokens, dept, code, stage)
            print(f"{code}: {stage}")
        return
    for number, stage in enumerate(("complete", "pending", "processing", "failed", "retest", "receipt", "claim", "raw", "review", "draft"), start=1):
        workflow(tokens, dept, f"HRDEMO-{number:02d}", stage)
        print(f"HRDEMO-{number:02d}: {stage}")
    check_assistant(tokens, "HRDEMO-01", args.ask_model)
    prepare_knowledge(os.environ.get("SEED_HR_DEMO_PASSWORD") or getpass("Password for hrknowledge: "))


if __name__ == "__main__":
    main()
