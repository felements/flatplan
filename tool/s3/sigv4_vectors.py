"""Writes the S3 SigV4 test vectors of test/sync/s3/sigv4_test.dart, as
botocore's S3SigV4Auth (AWS's own implementation) computes them.

Each case is a method, a URL already encoded the way the Dart client sends
it, headers and a body. The output is test/fixtures/s3/sigv4_botocore.json:
the canonical request, the string to sign and the Authorization header.
The credentials are AWS's documentation example key; the time is fixed.

Run it only to add or change a case; the fixture is committed:

    python3 -m venv /tmp/botovenv && /tmp/botovenv/bin/pip install botocore
    /tmp/botovenv/bin/python -I tool/s3/sigv4_vectors.py > test/fixtures/s3/sigv4_botocore.json

The committed fixture was written with botocore 1.45.8.
"""
import datetime
import json

import botocore.auth
from botocore.auth import S3SigV4Auth
from botocore.awsrequest import AWSRequest
from botocore.credentials import Credentials

FIXED = datetime.datetime(2026, 12, 24, 10, 0, 0)
botocore.auth.get_current_datetime = lambda *a, **k: FIXED
creds = Credentials("AKIDEXAMPLE", "wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY")

cases = [
    ("get-object-path-style-unicode-key", "eu-central-1", "GET",
     "https://s3.eu-central-1.amazonaws.com/family-budget/%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/2026-09-september.yaml",
     {}, b""),
    ("list-objects-v2-virtual-host-continuation", "eu-central-1", "GET",
     "https://family-budget.s3.eu-central-1.amazonaws.com/?continuation-token=1%2Fab%2B%3D&delimiter=%2F&list-type=2&prefix=budget%2F",
     {}, b""),
    ("list-objects-v2-root-prefix-empty", "us-east-1", "GET",
     "https://localhost:9443/flatplan?delimiter=%2F&list-type=2&prefix=",
     {}, b""),
    ("put-object-if-match-custom-port", "garage", "PUT",
     "http://localhost:9444/flatplan/budget/2026-09-september.yaml",
     {"Content-Type": "application/yaml; charset=utf-8", "If-Match": "\"6654c734ccab8f440ff0825eb443dc7f\""},
     "id: p1\nnote: Café – 5 €\n".encode("utf-8")),
    ("put-object-if-none-match", "auto", "PUT",
     "https://0123456789abcdef.r2.cloudflarestorage.com/budget/b.yaml",
     {"Content-Type": "application/yaml; charset=utf-8", "If-None-Match": "*"},
     b"id: p2\n"),
    ("delete-object-if-match-virtual-host", "eu-central-1", "DELETE",
     "https://family-budget.s3.eu-central-1.amazonaws.com/budget/old.yaml",
     {"If-Match": "\"0000\""}, b""),
]

out = []
for name, region, method, url, headers, body in cases:
    req = AWSRequest(method=method, url=url, data=body, headers=dict(headers))
    req.context["payload_signing_enabled"] = True
    auth = S3SigV4Auth(creds, "s3", region)
    auth.add_auth(req)
    authorization = req.headers["Authorization"]
    del req.headers["Authorization"]
    canonical = auth.canonical_request(req)
    sts = auth.string_to_sign(req, canonical)
    out.append({
        "name": name,
        "region": region,
        "method": method,
        "url": url,
        "headers": headers,
        "body": body.decode("utf-8"),
        "canonical_request": canonical,
        "string_to_sign": sts,
        "authorization": authorization,
        "x_amz_date": req.headers["X-Amz-Date"],
        "x_amz_content_sha256": req.headers["X-Amz-Content-SHA256"],
    })
print(json.dumps(out, ensure_ascii=False, indent=2))
