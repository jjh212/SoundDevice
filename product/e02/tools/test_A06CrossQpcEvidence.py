import csv
import tempfile
import unittest
from pathlib import Path
from A06CrossQpcEvidence import compare, timelines, analyze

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
    def write(self, path, api, rows):
        keys = ['epoch', 'seq', 'frequency'] if api == 'ASIO' else ['session_id', 'record_seq', 'qpc_frequency']
        with path.open('w', newline='') as f:
            w = csv.writer(f); w.writerow(keys + ['first_frame', 'frames', 'p1_qpc', 'p2_qpc', 'flags']); w.writerows(rows)
    def test_multi_epoch_eos(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / 'wasapi.csv'
            self.write(path, 'WASAPI', [[1,0,10,0,64,10,11,0],[1,1,10,64,0,20,21,1],[2,0,10,0,64,40,41,1]])
            es = timelines(path, 'WASAPI'); self.assertEqual(len(es),2); self.assertEqual(es[0]['qpcs'],[10]); self.assertEqual(es[0]['eos']['frames'],0); self.assertEqual(es[1]['qpcs'],[40]); self.assertEqual(es[1]['eos']['frames'],64)
    def test_no_cross_epoch_gap_as_overlap(self):
        with tempfile.TemporaryDirectory() as d:
            a,b=Path(d)/'asio.csv',Path(d)/'wasapi.csv'
            self.write(a,'ASIO',[[1,0,10,0,64,10,11,0],[2,0,10,0,64,50,51,0]])
            self.write(b,'WASAPI',[[1,0,10,0,64,30,31,0]])
            self.assertEqual(analyze(timelines(a,'ASIO'),timelines(b,'WASAPI'))['D3'],'OPEN')
    def test_invalid(self):
        with tempfile.TemporaryDirectory() as d:
            path=Path(d)/'x.csv'
            for api, rows in [('ASIO',[[1,0,10,0,0,10,11,0]]),('WASAPI',[[1,0,10,0,0,10,11,0]]),('WASAPI',[[1,0,10,0,0,10,11,1],[1,1,10,0,64,20,21,0]]),('ASIO',[[1,1,10,64,64,10,11,0]]),('ASIO',[[1,0,10,0,64,10,11,0],[1,2,10,64,64,20,21,0]]),('ASIO',[[1,0,10,0,64,10,11,0],[2,0,10,0,64,20,21,0],[1,0,10,0,64,30,31,0]])]:
                self.write(path,api,rows)
                with self.assertRaises(ValueError): timelines(path,api)
if __name__=='__main__': unittest.main()
