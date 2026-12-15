#!/usr/bin/env python3
"""Validate the supplied CSV records without connecting to a database."""
import csv
import hashlib
import json
from collections import Counter, defaultdict
from datetime import date, datetime, timedelta
from decimal import Decimal
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read_csv(path, expected_columns):
    with path.open(newline='', encoding='utf-8') as stream:
        reader = csv.DictReader(stream)
        require(reader.fieldnames == expected_columns, f'{path.name}: header mismatch')
        rows = list(reader)
    require(all(None not in row and None not in row.values() for row in rows),
            f'{path.name}: malformed row')
    return rows


def main():
    manifest = json.loads((DATA / 'manifest.json').read_text())
    tables = {}
    indexes = {}
    for name, spec in manifest['tables'].items():
        path = DATA / spec['file']
        require(hashlib.sha256(path.read_bytes()).hexdigest() == spec['sha256'],
                f'{path.name}: source differs from supplied data')
        rows = read_csv(path, [c['name'] for c in spec['columns']])
        require(len(rows) == spec['rows'], f'{path.name}: wrong row count')
        keys = [tuple(row[c] for c in spec['primary_key']) for row in rows]
        require(len(set(keys)) == len(keys), f'{path.name}: duplicate primary key')
        for row in rows:
            for col in spec['columns']:
                value = row[col['name']]
                require(value != '' or col['nullable'],
                        f"{path.name}: missing {col['name']}")
                if not value:
                    continue
                kind = col['type']
                if kind == 'INTEGER':
                    int(value)
                elif kind.startswith('NUMERIC'):
                    Decimal(value)
                elif kind == 'DATE':
                    date.fromisoformat(value)
                elif kind == 'TIME':
                    datetime.strptime(value, '%H:%M:%S')
                elif kind == 'TIMESTAMPTZ':
                    datetime.fromisoformat(value)
        tables[name] = rows
        indexes[name] = {key: row for key, row in zip(keys, rows)}

    for name, spec in manifest['tables'].items():
        for col in spec['columns']:
            ref = col.get('references')
            if not ref:
                continue
            valid = {r[ref['column']] for r in tables[ref['table']]}
            for row in tables[name]:
                value = row[col['name']]
                require(value == '' or value in valid,
                        f"{name}.{col['name']}: missing parent {value}")

    capacities = {r['auditorium_id']: int(r['capacity']) for r in tables['auditoriums']}
    seats = {r['seat_id']: r for r in tables['seats']}
    shows = {r['showtime_id']: r for r in tables['showtimes']}
    seat_counts = Counter(r['auditorium_id'] for r in tables['seats'])
    require(all(seat_counts[k] == v for k, v in capacities.items()),
            'Auditorium capacity does not match seat count')
    require(len({(r['auditorium_id'], r['row_label'], r['seat_number'])
                 for r in tables['seats']}) == len(seats), 'Duplicate seat label')
    reservations = set()
    for ticket in tables['tickets']:
        require(seats[ticket['seat_id']]['auditorium_id'] ==
                shows[ticket['showtime_id']]['auditorium_id'],
                'Ticket seat belongs to another auditorium')
        key = (ticket['showtime_id'], ticket['seat_id'])
        require(key not in reservations, 'Duplicate reservation')
        reservations.add(key)
        show = shows[ticket['showtime_id']]
        start = datetime.fromisoformat(show['show_date'] + 'T' + show['start_time'])
        # Compare the purchase instant in the theater’s local time.
        bought = datetime.fromisoformat(ticket['purchased_at']).astimezone(
            ZoneInfo('America/Indiana/Indianapolis')).replace(tzinfo=None)
        require(bought < start, 'Ticket purchase is after showtime')
        require(Decimal(ticket['price_paid']) >= 0, 'Negative ticket price')

    runtimes = {r['movie_id']: int(r['runtime_minutes']) for r in tables['movies']}
    schedule = defaultdict(list)
    for show in shows.values():
        start = datetime.fromisoformat(show['show_date'] + 'T' + show['start_time'])
        schedule[show['auditorium_id']].append(
            (start, start + timedelta(minutes=runtimes[show['movie_id']]))
        )
    for events in schedule.values():
        events.sort()
        require(all(a[1] <= b[0] for a, b in zip(events, events[1:])),
                'Overlapping showtimes')
    sale_ids = {r['sale_id'] for r in tables['sale_items']}
    require(sale_ids == {r['sale_id'] for r in tables['sales']}, 'Sale without items')
    for row in tables['sale_items']:
        require(int(row['quantity']) > 0 and Decimal(row['unit_price']) >= 0,
                'Invalid sale quantity or historical unit price')
    dates = sorted({s['show_date'] for s in shows.values()})
    require(len(dates) == 42 and dates[0] == manifest['date_range'][0]
            and dates[-1] == manifest['date_range'][1], 'Wrong schedule period')
    require(all(date.fromisoformat(b) - date.fromisoformat(a) == timedelta(days=1)
                for a, b in zip(dates, dates[1:])), 'Missing schedule day')

    combined = manifest['combined']
    path = DATA / combined['file']
    require(hashlib.sha256(path.read_bytes()).hexdigest() == combined['sha256'],
            'Combined CSV differs from supplied data')
    rows = read_csv(path, combined['columns'])
    require(len(rows) == combined['rows'], 'Wrong combined row count')
    grouped = defaultdict(list)
    for row in rows:
        name = row['record_type']
        require(name in tables, f'Unknown record_type: {name}')
        columns = [c['name'] for c in manifest['tables'][name]['columns']]
        require(all(v == '' for k, v in row.items()
                    if k != 'record_type' and k not in columns),
                'Combined CSV has values outside its record type')
        grouped[name].append({c: row[c] for c in columns})
    require(all(grouped[name] == values for name, values in tables.items()),
            'Combined CSV does not match the individual files')
    print(f"PASS: {len(tables)} table CSVs, {len(rows):,} source records, "
          'valid references, seats, schedules, purchases, and combined CSV.')


if __name__ == '__main__':
    main()
