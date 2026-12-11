import json
import unittest
from unittest.mock import patch, MagicMock

from seed_intent_router import route


class IntentRoutingRegression(unittest.TestCase):
    def test_processing_request_respects_permissions(self):
        text = "我要办理玉米种子加工业务，投入1000千克，产出960千克，损耗40千克，请帮我生成加工业务草稿。"
        with patch("seed_intent_router.urllib.request.urlopen") as model:
            self.assertEqual(route(text, ["processing", "knowledge"])["skill"], "processing")
            denied = route(text, ["knowledge"])
            self.assertIsNone(denied["skill"])
            self.assertEqual(denied["status"], "CLARIFY")
            model.assert_not_called()

    def test_task_query_does_not_become_knowledge(self):
        with patch("seed_intent_router.urllib.request.urlopen") as model:
            result = route("帮我查询目前待处理的生产任务，整理对应的生产计划、批次编号、任务状态，并告诉我下一步需要进行什么操作。", ["production", "knowledge"])
            self.assertIsNone(result["skill"])
            self.assertEqual(result["status"], "CLARIFY")
            model.assert_not_called()

    def test_other_explicit_drafts(self):
        with patch("seed_intent_router.urllib.request.urlopen") as model:
            for text, skill in [("办理入库业务", "receipt"), ("录入检测报告", "inspection"), ("生成生产计划", "production"), ("填写田间记录", "field_records")]:
                with self.subTest(skill=skill):
                    self.assertEqual(route(text, [skill, "knowledge"])["skill"], skill)
                    self.assertIsNone(route(text, ["knowledge"])["skill"])
            model.assert_not_called()

    def test_knowledge_still_uses_model(self):
        with patch("seed_intent_router.urllib.request.urlopen") as model:
            response = MagicMock()
            response.read.return_value = json.dumps({"message": {"content": '{"skill":"knowledge"}'}}).encode()
            model.return_value.__enter__.return_value = response
            self.assertEqual(route("查询企业质量管理制度", ["knowledge"])["skill"], "knowledge")
            model.assert_called_once()

    def test_model_cannot_select_disallowed_skill(self):
        with patch("seed_intent_router.urllib.request.urlopen") as model:
            response = MagicMock()
            response.read.return_value = json.dumps({"message": {"content": '{"skill":"processing"}'}}).encode()
            model.return_value.__enter__.return_value = response
            with self.assertRaises(ValueError):
                route("请帮忙", ["knowledge"])


if __name__ == "__main__":
    unittest.main()
