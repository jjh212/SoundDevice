import csv
import tempfile
import unittest
from pathlib import Path
from A06CrossQpcEvidence import compare, timeline


class EvidenceTest(unittest.TestCase):
    def test_interleaving(self):
        r = compare((10, [1, 4, 7]), (10, [2, 5, 8]))
        self.assertEqual(r['WASAPI_inside_consecutive_ASIO_records'], 2)
        self.assertEqual(r['ASIO_inside_consecutive_WASAPI_records'], 2)
        self.assertEqual(r['D3'], 'REVIEW_REQUIRED')
    def test_separate_not_refusal(self):
        self.assertEqual(compare((10, [1, 2]), (10, [3, 4]))['D3'], 'OPEN')
    def test_equal_tick(self):
        self.assertEqual(compare((10, [1, 3]), (10, [3, 4]))['equal_QPC_ticks'], 1)
    def test_missing(self):
        self.assertEqual(compare((10, []), (10, [1, 4]))['D3'], 'OPEN')
    def test_bad_frequency(self):
        with self.assertRaises(ValueError):
            compare((10, [1]), (11, [1]))
    def test_full_epoch_and_sequence(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / 'AppRecords.csv'
            for api, keys in [('ASIO', ['epoch', 'seq', 'frequency']),
                              ('WASAPI', ['session_id', 'record_seq', 'qpc_frequency'])]:
                def write(seq):
                    with path.open('w', newline='') as f:
                        w = csv.writer(f)
                        w.writerow(keys + ['first_frame', 'frames', 'p1_qpc', 'p2_qpc'])
                        w.writerow([1, 0, 10, 0, 64, 10, 11])
                        w.writerow([1, seq, 10, 64, 64, 20, 21])
                write(1)
                self.assertEqual(timeline(path, api), (10, [10, 20]))
                write(2)
                with self.assertRaises(ValueError):
                    timeline(path, api)


if __name__ == '__main__':
    unittest.main()
