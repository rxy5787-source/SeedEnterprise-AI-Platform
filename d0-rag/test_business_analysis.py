import json
import unittest
from unittest.mock import patch
from urllib.error import HTTPError, URLError
from server import Handler, Problem

class BusinessAnalysisTests(unittest.TestCase):
    def handler(self, scenario="quality"):
        h = Handler.__new__(Handler)
        h.path = "/d0-rag-api/business-analysis"
        h.command = "POST"
        h.headers = {"Authorization": "Bearer test", "tenant-id": "7"}
        h.identity = lambda: ((7, 42), set())
        h.body = lambda limit: json.dumps({"scenario": scenario, "question": "质量结果是什么？"}).encode()
        return h

    def test_empty_does_not_call_model(self):
        with patch("server.local_json", return_value={"code": 0, "data": {"items": []}}) as call:
            result = self.handler().routes()
        self.assertIsNone(result["model"])
        self.assertEqual(call.call_count, 1)
        self.assertEqual(call.call_args.kwargs["headers"]["tenant-id"], "7")

    def test_denied_does_not_call_model(self):
        with patch("server.local_json", return_value={"code": 403}) as call:
            result = self.handler().routes()
        self.assertEqual(result["unavailable"], ["reports"])
        self.assertEqual(call.call_count, 1)

    def test_unknown_scenario(self):
        with patch("server.local_json") as call:
            with self.assertRaises(Problem):
                self.handler("unknown").routes()
            call.assert_not_called()

    def test_evidence_and_field_allowlist(self):
        page = {"code": 0, "data": {"items": [{"report_no": "R1", "secret": "hidden"}]}}
        model = {"message": {"content": json.dumps({"answer": "R1", "references": [1]})}}
        with patch("server.local_json", side_effect=[page, model]) as call:
            result = self.handler().routes()
        self.assertEqual(result["sources"][0]["record"], {"report_no": "R1"})
        self.assertNotIn("hidden", str(call.call_args))
        self.assertEqual(call.call_args_list[0].kwargs["headers"]["Authorization"], "Bearer test")

    def test_invalid_reference(self):
        page = {"code": 0, "data": {"items": [{"report_no": "R1"}]}}
        model = {"message": {"content": json.dumps({"answer": "unsupported", "references": [2]})}}
        with patch("server.local_json", side_effect=[page, model]):
            result = self.handler().routes()
        self.assertEqual(result["sources"], [])
        self.assertNotIn("unsupported", result["answer"])

    def targeted(self, scenario, resource, record_id):
        h = self.handler(scenario)
        h.body = lambda limit: json.dumps({"scenario": scenario, "question": "核对记录", "target": {"resource": resource, "id": record_id}}).encode()
        return h

    def test_target_exact_detail(self):
        detail = {"code": 0, "data": {"id": "123", "report_no": "R123"}}
        model = {"message": {"content": json.dumps({"answer": "R123", "references": [1]})}}
        with patch("server.local_json", side_effect=[detail, model]) as call:
            result = self.targeted("quality", "reports", "123").routes()
        self.assertTrue(call.call_args_list[0].args[0].endswith("/reports/123"))
        self.assertEqual(result["sources"][0]["record"]["report_no"], "R123")

    def test_target_denied_or_wrong_id(self):
        for detail in ({"code": 403}, {"code": 0, "data": {"id": "124"}}):
            with patch("server.local_json", return_value=detail) as call:
                result = self.targeted("quality", "reports", "123").routes()
            self.assertIsNone(result["model"])
            self.assertEqual(call.call_count, 1)

    def test_target_invalid_resource_or_id(self):
        for resource, record_id in (("inventory", "123"), ("reports", "../123"), ("reports", "0")):
            with patch("server.local_json") as call:
                with self.assertRaises(Problem):
                    self.targeted("quality", resource, record_id).routes()
                call.assert_not_called()

    def test_trace_authorized_relations(self):
        detail = {"code": 0, "data": {"id": "123", "batch_no": "B123"}}
        trace = {"code": 0, "data": {"nodes": [
            {"resource": "reports", "id": "456", "data": {"id": "456", "report_no": "R456", "secret": "hidden"}}
        ], "edges": [
            {"fromResource": "processing-batches", "fromId": "123", "toResource": "reports", "toId": "456", "relation": "inspection"},
            {"fromResource": "processing-batches", "fromId": "123", "toResource": "reports", "toId": "999", "relation": "inspection"}
        ], "limited": False}}
        model = {"message": {"content": json.dumps({"answer": "R456", "references": [1, 2]})}}
        with patch("server.local_json", side_effect=[detail, trace, model]) as call:
            result = self.targeted("production", "processing-batches", "123").routes()
        self.assertTrue(call.call_args_list[1].args[0].endswith("/trace/123?type=processing"))
        self.assertEqual(result["trace"]["relations"], [{"from": 1, "to": 2, "relation": "inspection"}])
        self.assertNotIn("hidden", str(call.call_args))

    def test_research_master_list(self):
        varieties = {"code": 0, "data": [{"id": "1", "name": "V1", "crop": "corn"}]}
        sites = {"code": 403}
        plans = {"code": 0, "data": {"items": []}}
        model = {"message": {"content": json.dumps({"answer": "V1", "references": [1]})}}
        with patch("server.local_json", side_effect=[varieties, sites, plans, model]):
            result = self.handler("research").routes()
        self.assertEqual(result["sources"][0]["resource"], "varieties")
        self.assertEqual(result["unavailable"], ["sites"])

    def test_model_failure_preserves_authorized_records(self):
        page = {"code": 0, "data": {"items": [{"report_no": "R1", "secret": "hidden"}]}}
        failures = [URLError("connection refused"), TimeoutError("timeout"),
                    HTTPError("http://localhost", 503, "unavailable", {}, None),
                    {"message": {"content": "invalid json"}}, None,
                    {"message": None}]
        for failure in failures:
            with self.subTest(failure=str(failure)):
                with patch("server.local_json", side_effect=[page, failure]):
                    result = self.handler().routes()
                self.assertIsNone(result["model"])
                self.assertEqual(result["sources"][0]["record"], {"report_no": "R1"})
                self.assertIn("未生成AI分析", result["answer"])

    def test_model_failure_preserves_trace(self):
        detail = {"code": 0, "data": {"id": "123", "batch_no": "B123"}}
        trace = {"code": 0, "data": {"nodes": [
            {"resource": "reports", "id": "456", "data": {"id": "456", "report_no": "R456"}}
        ], "edges": [
            {"fromResource": "processing-batches", "fromId": "123", "toResource": "reports", "toId": "456", "relation": "inspection"}
        ], "limited": False}}
        with patch("server.local_json", side_effect=[detail, trace, TimeoutError()]):
            result = self.targeted("production", "processing-batches", "123").routes()
        self.assertIsNone(result["model"])
        self.assertEqual(len(result["sources"]), 2)
        self.assertEqual(result["trace"]["relations"], [{"from": 1, "to": 2, "relation": "inspection"}])

    def test_exact_visible_identifier_limits_citations(self):
        handler = self.handler()
        handler.body = lambda limit: json.dumps({"scenario": "quality", "question": "请查HRDEMO-01-REPORT的结果"}).encode()
        page = {"code": 0, "data": {"items": [
            {"report_no": "HRDEMO-01-REPORT-RETEST", "rule_result": "FAIL"},
            {"report_no": "HRDEMO-01-REPORT", "rule_result": "PASS"},
            {"report_no": "HRDEMO-02-REPORT", "rule_result": "FAIL"},
        ]}}
        model = {"message": {"content": json.dumps({"answer": "PASS", "references": [1]})}}
        with patch("server.local_json", side_effect=[page, model]) as call:
            result = handler.routes()
        self.assertEqual([item["record"]["report_no"] for item in result["sources"]], ["HRDEMO-01-REPORT"])
        self.assertNotIn("RETEST", str(call.call_args))
        self.assertNotIn("HRDEMO-02-REPORT", str(call.call_args))

if __name__ == "__main__":
    unittest.main()
