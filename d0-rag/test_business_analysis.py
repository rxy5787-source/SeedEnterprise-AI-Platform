import json
import unittest
from unittest.mock import patch
from urllib.error import HTTPError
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

if __name__ == "__main__":
    unittest.main()
