# decode_token.py
from jose import jwt
import time

token = "eyJhbGciOiJIUzI1NiIsImtpZCI6Ilh5U25LajhEb1lkY0poekciLCJ0eXAiOiJKV1QifQ.eyJpc3MiOiJodHRwczovL3N4ZWxtenR4aHZxa3Buemx1cHp3LnN1cGFiYXNlLmNvL2F1dGgvdjEiLCJzdWIiOiI0NjRhODc2ZC02MDYzLTQ1MTYtYjBhYi0wMzU2ZTgwNjU3M2QiLCJhdWQiOiJhdXRoZW50aWNhdGVkIiwiZXhwIjoxNzY0NDQ3NjE4LCJpYXQiOjE3NjQ0NDQwMTgsImVtYWlsIjoidGVzdDJAZ21haWwuY29tIiwicGhvbmUiOiIiLCJhcHBfbWV0YWRhdGEiOnsicHJvdmlkZXIiOiJlbWFpbCIsInByb3ZpZGVycyI6WyJlbWFpbCJdfSwidXNlcl9tZXRhZGF0YSI6eyJlbWFpbF92ZXJpZmllZCI6dHJ1ZX0sInJvbGUiOiJhdXRoZW50aWNhdGVkIiwiYWFsIjoiYWFsMSIsImFtciI6W3sibWV0aG9kIjoicGFzc3dvcmQiLCJ0aW1lc3RhbXAiOjE3NjQ0NDQwMTd9XSwic2Vzc2lvbl9pZCI6IjY4NGNmNmI5LTBjNDktNGNjNi04NzI3LWEwNGU3NDE3NzM2MSIsImlzX2Fub255bW91cyI6ZmFsc2V9.VyRnLdUSIxd_SEs2bPz0TvcmxG6QJLrPOMuFRqaKQYw"
claims = jwt.get_unverified_claims(token)
print("sub:", claims.get("sub"))
print("exp (unix):", claims.get("exp"))
print("exp (utc):", time.strftime('%Y-%m-%d %H:%M:%S UTC', time.gmtime(claims.get("exp"))))
print("iss:", claims.get("iss"))
