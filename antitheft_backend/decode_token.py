# decode_token.py
from jose import jwt
import time

token = "eyJhbGciOiJIUzI1NiIsImtpZCI6Ilh5U25LajhEb1lkY0poekciLCJ0eXAiOiJKV1QifQ.eyJpc3MiOiJodHRwczovL3N4ZWxtenR4aHZxa3Buemx1cHp3LnN1cGFiYXNlLmNvL2F1dGgvdjEiLCJzdWIiOiJlNWY3Y2Y0Ni1jZTY2LTRkNDEtODBkNC0zMjBjMjYzODQzM2MiLCJhdWQiOiJhdXRoZW50aWNhdGVkIiwiZXhwIjoxNzY0NjcyMjAxLCJpYXQiOjE3NjQ2Njg2MDEsImVtYWlsIjoidGVzdDNAZ21haWwuY29tIiwicGhvbmUiOiIiLCJhcHBfbWV0YWRhdGEiOnsicHJvdmlkZXIiOiJlbWFpbCIsInByb3ZpZGVycyI6WyJlbWFpbCJdfSwidXNlcl9tZXRhZGF0YSI6eyJlbWFpbF92ZXJpZmllZCI6dHJ1ZX0sInJvbGUiOiJhdXRoZW50aWNhdGVkIiwiYWFsIjoiYWFsMSIsImFtciI6W3sibWV0aG9kIjoicGFzc3dvcmQiLCJ0aW1lc3RhbXAiOjE3NjQ2Njg2MDF9XSwic2Vzc2lvbl9pZCI6IjQ0ZDQ5YWE0LWU1MzYtNGZmMS04ZDFmLTFhYzRmZjRjN2IzZiIsImlzX2Fub255bW91cyI6ZmFsc2V9.m-7D2dEtMxz4fMDle7ZVdgJDVRDMyNq1s3nNu0hHfpo"
claims = jwt.get_unverified_claims(token)
print("sub:", claims.get("sub"))
print("exp (unix):", claims.get("exp"))
print("exp (utc):", time.strftime('%Y-%m-%d %H:%M:%S UTC', time.gmtime(claims.get("exp"))))
print("iss:", claims.get("iss"))
