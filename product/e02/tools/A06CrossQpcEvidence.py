"""Compare natural ASIO and WASAPI publication timelines, not application media.
Only use files from the same host, boot and clock domain. No lack-of-overlap
result proves an API rejected a request. Route/identity/terminal evidence is
required independently before judging D3.
"""
import argparse
import bisect
import csv
import json
from pathlib import Path


def timeline(path, api):
    seq_key, epoch_key, frequency_key = (
        ('seq', 'epoch', 'frequency') if api == 'ASIO'
        else ('record_seq', 'session_id', 'qpc_frequency')
    )
    qpcs, frequency, epoch, previous_seq, next_frame = [], None, None, None, 0
    with Path(path).open(encoding='utf-8-sig', newline='') as stream:
        for row in csv.DictReader(stream):
            q, p2 = int(row['p1_qpc']), int(row['p2_qpc'])
            f, seq, e = int(row[frequency_key]), int(row[seq_key]), int(row[epoch_key])
            first, frames = int(row['first_frame']), int(row['frames'])
            if not qpcs:
                frequency, epoch = f, e
            if (q <= 0 or p2 < q or f <= 0 or f != frequency or e <= 0 or e != epoch
                    or frames <= 0 or seq < 0 or first < 0
                    or (qpcs and (q < qpcs[-1] or seq != previous_seq + 1 or first != next_frame))):
                raise ValueError(f'{api} malformed, discontinuous or mixed-epoch timeline: {path}')
            if not qpcs and (seq != 0 or first != 0):
                raise ValueError(f'{api} full epoch prefix unavailable: {path}')
            qpcs.append(q)
            previous_seq, next_frame = seq, first + frames
    return frequency, qpcs


def compare(a, b):
    fa, x = a
    fb, y = b
    if not x or not y:
        return {'observation': 'NO_PAIRED_PCM_EVIDENCE', 'D3': 'OPEN'}
    if fa != fb:
        raise ValueError('QPC frequencies differ; cannot compare')
    # A B record between two consecutive A records is observable interleaving.
    # Timestamps alone do not establish the rejection/ownership API result.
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
    return {
        'observation': 'INTERLEAVED_OR_EQUAL_QPC_PUBLICATIONS' if ab or ba or common
        else 'NO_INTERLEAVING_OBSERVED',
        'D3': 'REVIEW_REQUIRED' if ab or ba or common else 'OPEN',
        'frequency': fa, 'ASIO_records': len(x), 'WASAPI_records': len(y),
        'ASIO_first_last': [x[0], x[-1]], 'WASAPI_first_last': [y[0], y[-1]],
        'span_overlap_ticks': overlap, 'equal_QPC_ticks': common,
        'WASAPI_inside_consecutive_ASIO_records': ab,
        'ASIO_inside_consecutive_WASAPI_records': ba,
        'max_enclosing_ASIO_gap_ticks': gap_a,
        'max_enclosing_WASAPI_gap_ticks': gap_b,
        'limits': 'Same QPC domain, product identity, route and terminal must be verified. No overlap is not rejection proof.'
    }


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('asio_csv', help='ASIO full epoch AppRecords.csv')
    p.add_argument('wasapi_csv', help='WASAPI full epoch AllP2Timeline.csv')
    args = p.parse_args()
    print(json.dumps(compare(timeline(args.asio_csv, 'ASIO'), timeline(args.wasapi_csv, 'WASAPI')), indent=2))


if __name__ == '__main__':
    main()
