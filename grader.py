import getpass
import os
import csv
import psycopg
import pathlib
import re
from collections import Counter

LOCAL_USER = getpass.getuser()
DB_DSN = f"host=/tmp port=5432 dbname={LOCAL_USER} user={LOCAL_USER}"

POINTS = {
    1: 1, 2: 1, 3: 1, 4: 1, 5: 1,
    6: 1, 7: 1, 8: 1, 9: 1, 10: 1,
    11: 2, 12: 2, 13: 2, 14: 2, 15: 2
}

def run_query(conn, sql):
    """Execute SQL and return [header] + rows."""
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            rows = cur.fetchall()
            cols = [desc[0] for desc in cur.description]
        return [cols] + [[("" if v is None else str(v)) for v in r] for r in rows]
    except Exception as e:
        conn.rollback()
        raise e

def read_csv(path):
    with open(path, newline="") as f:
        return list(csv.reader(f))

def normalize(rows):
    return [[str(c).strip() for c in row] for row in rows]

def split_queries(sql_text):
    """
    Split a student's single .sql file into queries by semicolon.
    Removes -- and /* ... */ comments.
    """
    no_single = re.sub(r'--.*', '', sql_text)

    no_block = re.sub(r'/\*.*?\*/', '', no_single, flags=re.S)

    raw_queries = [q.strip() for q in no_block.split(';') if q.strip()]
    queries = {}
    for i, q in enumerate(raw_queries, start=1):
        if i <= 15:
            queries[i] = q
    return queries

def compare_outputs(actual, expected):
    """Compare query results, ignoring row order and column order, but enforcing column count."""
    if not actual and not expected:
        return True, "OK (both empty)"
    if not expected:
        return False, "Unexpected output (expected empty)"
    if not actual:
        return False, "No output but expected results"

    if len(actual[0]) != len(expected[0]):
        return False, (
            f"Column count mismatch. "
            f"Expected {len(expected[0])} cols, got {len(actual[0])} cols"
        )

    actual_rows = actual[1:]
    expected_rows = expected[1:]

    actual_converted = [tuple(sorted(r)) for r in actual_rows]
    expected_converted = [tuple(sorted(r)) for r in expected_rows]

    ca = Counter(actual_converted)
    ce = Counter(expected_converted)

    if ca == ce:
        return True, "OK (unordered rows, unordered cols)"
    missing = []
    extra = []
    for row, cnt in (ce - ca).items():
        missing.append(f"{list(row)} x{cnt}")
        if len(missing) >= 3:
            break
    for row, cnt in (ca - ce).items():
        extra.append(f"{list(row)} x{cnt}")
        if len(extra) >= 3:
            break
    msg_parts = []
    if missing:
        msg_parts.append("Missing: " + "; ".join(missing))
    if extra:
        msg_parts.append("Unexpected: " + "; ".join(extra))
    return False, "Mismatch (ignoring order): " + " | ".join(msg_parts)

def grade_student_file(student_file, conn):
    student_name = pathlib.Path(student_file).stem
    sql_text = pathlib.Path(student_file).read_text()
    queries = split_queries(sql_text)

    results = {"student": student_name, "score": 0}

    for qnum in range(1, 16):
        exp_file = f"tests/expected/q{qnum:02d}.csv"
        key = f"q{qnum:02d}"
        comment_key = f"{key}_comment"

        if not os.path.exists(exp_file):
            results[key] = 0
            results[comment_key] = "No golden file"
            continue

        exp = normalize(read_csv(exp_file))
        sql = queries.get(qnum)

        if not sql:
            results[key] = 0
            results[comment_key] = "Missing query"
            continue

        try:
            actual = normalize(run_query(conn, sql))
            ok, msg = compare_outputs(actual, exp)
            if ok:
                results[key] = POINTS[qnum]
                results[comment_key] = msg
                results["score"] += POINTS[qnum]
            else:
                results[key] = 0
                results[comment_key] = msg
        except Exception as e:
            results[key] = 0
            results[comment_key] = f"Error: {e}"

    return results

def main():
    submissions = list(pathlib.Path("submissions").glob("*.sql"))
    fieldnames = ["student"]
    for q in range(1, 16):
        fieldnames.append(f"q{q:02d}")
        fieldnames.append(f"q{q:02d}_comment")
    fieldnames.append("score")

    with psycopg.connect(DB_DSN) as conn, open("grades.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        for sub_file in submissions:
            res = grade_student_file(sub_file, conn)
            writer.writerow(res)
            print(f"Graded {res['student']}: {res['score']} points")

if __name__ == "__main__":
    main()
