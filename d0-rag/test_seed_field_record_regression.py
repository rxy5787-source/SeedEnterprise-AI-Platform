import unittest
from seed_draft_registry import validate_draft, clarification

class FieldRecordRegression(unittest.TestCase):
    def row(self, date="2020-10-15T08:00:00", description="完成小麦播种"):
        return {"recordType":"播种","occurredAt":date,"description":description}

    def test_valid_date(self):
        row = self.row()
        result = validate_draft("field_records", {"records":[row]})
        self.assertEqual(result["fields"]["records"], [row])
        self.assertFalse(result["missing"])
        self.assertFalse(result["issues"])

    def test_future_date_requires_review(self):
        result = validate_draft("field_records", {"records":[self.row("2999-01-01T08:00:00")]})
        self.assertTrue(result["issues"])
        self.assertEqual(clarification(result)["status"], "NEEDS_CLARIFICATION")

    def test_invalid_date_missing(self):
        result = validate_draft("field_records", {"records":[self.row("2020-02-30T08:00:00")]})
        self.assertIn("第1条:occurredAt", result["missing"])

    def test_exact_duplicate(self):
        result = validate_draft("field_records", {"records":[self.row(),self.row()]})
        self.assertEqual(len(result["fields"]["records"]),1)
        self.assertTrue(result["issues"])

    def test_missing_description(self):
        result = validate_draft("field_records", {"records":[self.row(description=" ")]})
        self.assertIn("第1条:description",result["missing"])
        self.assertEqual(clarification(result)["status"],"NEEDS_CLARIFICATION")

if __name__ == "__main__":
    unittest.main()
