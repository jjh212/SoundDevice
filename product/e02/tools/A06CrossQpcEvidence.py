"""Analyze full publication epochs from one verified host/boot/QPC domain.
No absence of overlapping records proves an API rejected a request.
Terminal status, product identity, actual routing and API result are independent.
"""
import argparse
import bisect
import csv
import json
from pathlib import Path


def timelines(path, api):
    """Preserve contiguous per-file epochs; EOS metadata never counts as PCM."""
    seq_key, epoch_key, frequency_key = (
        ('seq', 'epoch', 'frequency') if api == 'ASIO'
        else ('record_seq', 'session_id', 'qpc_frequency')
    )
    result, current, frequency, seen = [], None, None, set()
    with Path(path).open(encoding='utf-8-sig', newline='') as stream:
        for row in csv.DictReader(stream):
            q, p2 = int(row['p1_qpc']), int(row['p2_qpc'])
            f, seq, e = int(row[frequency_key]), int(row[seq_key]), int(row[epoch_key])
            first, frames, flags = int(row['first_frame']), int(row['frames']), int(row.get('flags', 0))
            if q <= 0 or p2 < q or f <= 0 or e <= 0 or seq < 0 or first < 0 or frames < 0:
                raise ValueError(f'{api} invalid timeline record: {path}')
            if frequency is None:
                frequency = f
            if f != frequency:
                raise ValueError(f'{api} mixed QPC frequencies: {path}')
            if current is None or current['epoch'] != e:
                if e in seen or seq or first or (current and q < current['last_qpc']):
                    raise ValueError(f'{api} missing epoch prefix or reused/out-of-order epoch: {path}')
                seen.add(e)
                current = {'source': str(path), 'epoch': e, 'frequency': f, 'qpcs': [],
                           'frames': 0, 'records': 0, 'last_qpc': q, 'eos': None}
                result.append(current)
            if (current['eos'] is not None or seq != current['records'] or first != current['frames']
                    or q < current['last_qpc']):
                raise ValueError(f'{api} nonconsecutive record or record after EOS: {path}')
            if api == 'WASAPI' and flags == 1:
                current['eos'] = {'seq': seq, 'first_frame': first, 'frames': frames,
                                  'p1_qpc': q, 'p2_qpc': p2}
            elif flags or not frames:
                raise ValueError(f'{api} invalid flags/zero-frame non-EOS record: {path}')
            if frames:
                current['qpcs'].append(q)
            current['frames'] += frames
            current['records'] += 1
            current['last_qpc'] = q
    return result


def compare(a, b):
    fa, x = a
    fb, y = b
    if fa is not None and fb is not None and fa != fb:
        raise ValueError('QPC frequencies differ; cannot compare')
    if not x or not y:
        return {'observation': 'NO_PAIRED_PCM_EVIDENCE', 'D3': 'OPEN'}
    def inside(outer, inner):
        result, largest = 0, 0
        for tick in inner:
            i = bisect.bisect_left(outer, tick)
            if i and i < len(outer) and outer[i-1] < tick < outer[i]:
                result += 1
                largest = max(largest, outer[i] - outer[i-1])
        return result, largest
    ab, gap_a = inside(x, y)
    ba, gap_b = inside(y, x)
    common = len(set(x).intersection(y))
    overlap = max(0, min(x[-1], y[-1]) - max(x[0], y[0]))
    return {'observation': 'INTERLEAVED_OR_EQUAL_QPC_PUBLICATIONS' if ab or ba or common
            else 'NO_INTERLEAVING_OBSERVED', 'D3': 'REVIEW_REQUIRED' if ab or ba or common else 'OPEN',
            'frequency': fa, 'ASIO_records': len(x), 'WASAPI_records': len(y),
            'ASIO_first_last': [x[0], x[-1]], 'WASAPI_first_last': [y[0], y[-1]],
            'span_overlap_ticks': overlap, 'equal_QPC_ticks': common,
            'WASAPI_inside_consecutive_ASIO_records': ab,
            'ASIO_inside_consecutive_WASAPI_records': ba,
            'max_enclosing_ASIO_gap_ticks': gap_a, 'max_enclosing_WASAPI_gap_ticks': gap_b}


def analyze(asio, wasapi):
    freqs = {e['frequency'] for e in asio + wasapi}
    if len(freqs) > 1:
        raise ValueError('Mixed QPC frequencies across epochs')
    # A gap across distinct epochs must not be treated as interleaving.
    pairs = []
    for a in asio:
        for b in wasapi:
            pair = compare((a['frequency'], a['qpcs']), (b['frequency'], b['qpcs']))
            pair.update(ASIO_source=a['source'], ASIO_epoch=a['epoch'],
                        WASAPI_source=b['source'], WASAPI_epoch=b['epoch'])
            pairs.append(pair)
    return {'D3': 'REVIEW_REQUIRED' if any(p['D3'] == 'REVIEW_REQUIRED' for p in pairs) else 'OPEN',
            'ASIO_epochs': [{k: v for k, v in e.items() if k != 'qpcs'} for e in asio],
            'WASAPI_epochs': [{k: v for k, v in e.items() if k != 'qpcs'} for e in wasapi],
            'pairs': pairs,
            'limits': 'Same host/boot/QPC, binary identity, route, normal terminal and real API request/result must be checked separately. EOS records are metadata; no overlap is not rejection proof.'}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--asio', nargs='*', default=[], help='Full AppRecords.csv files')
    p.add_argument('--wasapi', nargs='*', default=[], help='Full AllP2Timeline.csv files')
    args = p.parse_args()
    print(json.dumps(analyze([e for path in args.asio for e in timelines(path, 'ASIO')],
                             [e for path in args.wasapi for e in timelines(path, 'WASAPI')]), indent=2))


if __name__ == '__main__':
    main()
