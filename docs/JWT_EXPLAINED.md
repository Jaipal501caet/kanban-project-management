# JWT (JSON Web Token) Explained

## What is JWT?

JWT is a way to **securely transmit information** between a client (browser) and server in a **stateless, verifiable manner**.

Instead of the server remembering "this user is logged in" (session), the token **contains all the information** the server needs to verify the user.

---

## How JWT Works (Not How Ours Works Yet)

### Traditional Session-Based Auth (Old Way)

```
1. User logs in
   ↓
2. Server creates a session
   Session ID: 123abc
   Data: {user: "john", role: "admin"}
   
3. Server stores session in memory/database
   
4. Server sends Session ID to browser
   Response: Set-Cookie: session=123abc
   
5. Browser stores in cookies
   
6. User makes another request
   Browser sends: Cookie: session=123abc
   
7. Server looks up session 123abc in database
   finds: {user: "john", role: "admin"}
   
8. Verifies user and fulfills request
```

**Problem:** Server needs to remember session. Doesn't scale well.

---

### JWT-Based Auth (Our Way)

```
1. User logs in
   ↓
2. Server creates a JWT token containing:
   Header:  { "alg": "HS256", "typ": "JWT" }
   Payload: { "sub": "john", "role": "admin", "exp": 1674779322 }
   Secret:  Used to sign the token (kept secret on server)
   
3. Server sends entire token to browser (NOT stored on server)
   Response: { "access_token": "eyJ1c2VyIjoiand..." }
   
4. Browser stores token in localStorage (or cookie)
   
5. User makes another request
   Browser sends: Authorization: Bearer eyJ1c2VyIjoiand...
   
6. Server does NOT look up token in database
   Instead: Server verifies the token signature
   
7. If signature is valid:
   → Server knows data in token is legitimate
   → Server trusts the information in the token
   
8. Verifies user and fulfills request
```

**Advantage:** No server-side storage needed. Scales infinitely.

---

## JWT Structure

A JWT is three parts separated by dots:

```
header.payload.signature

eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
.
eyJzdWIiOiJ1c2VyIiwiZXhwIjoxNjc0Nzc5MzIyfQ
.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

### Part 1: Header

**Raw (before encoding):**
```json
{
  "alg": "HS256",
  "typ": "JWT"
}
```

**What it means:**
- `alg`: Algorithm used to sign = HS256 (HMAC with SHA-256)
- `typ`: Type of token = JWT

**Encoded (base64):** `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9`

### Part 2: Payload

**Raw (before encoding):**
```json
{
  "sub": "user",
  "exp": 1674779322,
  "iat": 1674693122
}
```

**What it means:**
- `sub`: Subject (who is this token for) = "user"
- `exp`: Expiration time (when does token expire) = Unix timestamp
- `iat`: Issued at time (when was token created) = Unix timestamp

**Encoded (base64):** `eyJzdWIiOiJ1c2VyIiwiZXhwIjoxNjc0Nzc5MzIyfQ`

### Part 3: Signature

**Created by:**
```
HMACSHA256(
  base64UrlEncode(header) + "." + base64UrlEncode(payload),
  "your-secret-key-from-.env"
)
```

**Result:** `SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`

**What it does:**
- Server signs the header+payload with a secret key
- Only server knows the secret key
- If anyone modifies header or payload, signature becomes invalid
- When receiving token, server verifies signature to prove it wasn't tampered with

---

## How Our App Creates Tokens

**File:** `backend/auth.py`

```python
from jose import jwt
from datetime import datetime, timedelta
from config import JWT_SECRET, JWT_ALGORITHM

def create_access_token(username: str):
    # Step 1: Create payload
    to_encode = {
        "sub": username,  # sub = username
        "exp": datetime.utcnow() + timedelta(days=30)  # expires in 30 days
    }
    
    # Step 2: Encode and sign with secret key
    encoded_jwt = jwt.encode(
        to_encode,
        JWT_SECRET,           # Secret from .env (e.g., "my-secret-key")
        algorithm="HS256"     # Use HS256 algorithm
    )
    
    # Step 3: Return token string
    return encoded_jwt
```

**What happens:**
1. Create payload: `{"sub": "user", "exp": 1674779322}`
2. Encode header: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9`
3. Encode payload: `eyJzdWIiOiJ1c2VyIiwiZXhwIjoxNjc0Nzc5MzIyfQ`
4. Sign with secret: Create signature `SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c`
5. Combine: `header.payload.signature` = complete token

---

## How Our App Validates Tokens

**File:** `backend/auth.py`

```python
def decode_token(token: str) -> Optional[TokenData]:
    try:
        # Step 1: Decode and verify signature
        payload = jwt.decode(
            token,
            JWT_SECRET,           # Same secret used to create token
            algorithms=["HS256"]
        )
        
        # Step 2: Extract username from payload
        username: str = payload.get("sub")
        
        # Step 3: Check if username exists
        if username is None:
            return None
        
        # Step 4: Return user data
        return TokenData(username=username)
        
    except JWTError:
        # If any error (invalid signature, expired, etc.), return None
        return None
```

**What validations happen:**
1. **Signature verification:** Check that `signature = HMAC(header.payload, secret)`
2. **Expiration check:** Check that current time < `exp` timestamp
3. **Format check:** Check that token has 3 parts separated by dots
4. **Content check:** Extract and validate the payload data

**If ANY check fails:** Return authentication error

---

## Token Lifecycle in Our App

### 1. Token Creation

```
User enters username/password
    ↓
Backend: POST /api/login
    ↓
Create token: jwt.encode({"sub": "user", "exp": future_time}, SECRET, "HS256")
    ↓
Return: { "access_token": "eyJ...", "token_type": "bearer" }
```

### 2. Token Storage

```
Frontend receives token
    ↓
Store in localStorage: localStorage.setItem('kanban_token', token)
    ↓
Token persists across:
  - Page refreshes
  - Browser closes and reopens
  - Until user clicks logout or 30 days pass
```

### 3. Token Usage

```
User makes API request
    ↓
Frontend: const token = localStorage.getItem('kanban_token')
    ↓
Add to request: Authorization: Bearer eyJ...
    ↓
Backend receives request
    ↓
Extract token from header
    ↓
Validate: jwt.decode(token, SECRET)
    ↓
If valid: Process request
If invalid: Return 401 Unauthorized
```

### 4. Token Expiration

```
Token contains: { "sub": "user", "exp": 1674779322 }
    ↓
When token used, server checks:
  current_time (1674693122) < exp_time (1674779322)?
    ↓
If YES: Token still valid
If NO: Token expired, return 401
    ↓
Frontend gets 401
    ↓
Clear localStorage
    ↓
Redirect to login
```

### 5. Token Logout

```
User clicks "Sign Out"
    ↓
Frontend: localStorage.removeItem('kanban_token')
    ↓
Token deleted from browser
    ↓
User redirected to login page
    ↓
Token still valid on server (stateless!), but client can't use it
```

**Note:** Token remains valid on server for 30 days even after logout (because stateless). This is normal for JWT apps.

---

## Security: Why JWT is Secure

### Scenario 1: Hacker tries to modify token payload

```
Original token:
  header.payload.signature
  eyJ...sub=user...kEEE5c

Hacker changes payload to:
  eyJ..sub=admin..kEEE5c
  (changed "user" to "admin")
```

**What happens:**
1. Server receives modified token
2. Server calculates signature of new header+payload
3. Calculated signature ≠ provided signature
4. Verification fails: 401 Unauthorized

**Why it's secure:** Hacker doesn't know the SECRET key, so can't create a valid signature.

### Scenario 2: Hacker replays old token

```
Token created: exp = 1674779322 (30 days)
   ↓
Current time becomes: 1674779323 (1 second later)
   ↓
Hacker tries to use token
   ↓
Server checks: current_time (1674779323) < exp_time (1674779322)?
   ↓
NO! Token expired
   ↓
401 Unauthorized
```

**Why it's secure:** Tokens have expiration dates.

### Scenario 3: Hacker steals token from localStorage

```
Hacker gains access to token: eyJ...
   ↓
Uses it to make API requests
   ↓
All requests work! (because token is valid)
```

**This IS a problem:** HTTPS + httpOnly cookies solve this (not in MVP).

---

## Comparison: Our Auth vs. Other Methods

| Method | Storage | Scalability | Security | Stateless |
|--------|---------|-------------|----------|-----------|
| **JWT (Ours)** | localStorage | Excellent | Good | Yes |
| **Sessions** | Server DB | Poor | Better | No |
| **OAuth2** | Token + Refresh | Excellent | Excellent | Yes |
| **Passport** | Server memory | Poor | Good | No |

---

## Common JWT Mistakes

### 1. Storing Secret in Code
❌ **Wrong:**
```python
JWT_SECRET = "my-secret-key"  # In code!
```

✓ **Right:**
```python
JWT_SECRET = os.getenv("JWT_SECRET")  # From .env
```

### 2. Not Setting Expiration
❌ **Wrong:**
```python
token_payload = {"sub": "user"}  # No exp!
```

✓ **Right:**
```python
token_payload = {
    "sub": "user",
    "exp": datetime.utcnow() + timedelta(days=30)
}
```

### 3. Using Same Secret for Multiple Algorithms
❌ **Wrong:**
```python
jwt.decode(token, secret, algorithms=["HS256", "RS256", "none"])
```

✓ **Right:**
```python
jwt.decode(token, secret, algorithms=["HS256"])
```

### 4. Not Validating on Receipt
❌ **Wrong:**
```python
payload = json.loads(base64.decode(token.split('.')[1]))  # No validation!
```

✓ **Right:**
```python
payload = jwt.decode(token, SECRET, algorithms=["HS256"])  # Validates!
```

---

## Testing JWT Tokens

### Create a Token Manually

```python
from jose import jwt
from datetime import datetime, timedelta

token = jwt.encode(
    {"sub": "test_user", "exp": datetime.utcnow() + timedelta(hours=1)},
    "test-secret",
    algorithm="HS256"
)
print(token)  # eyJhbGc...
```

### Decode a Token

```python
from jose import jwt

token = "eyJhbGc..."
payload = jwt.decode(token, "test-secret", algorithms=["HS256"])
print(payload)  # {"sub": "test_user", "exp": 1674779322}
```

### Check Token on JWT.io

1. Go to https://jwt.io
2. Paste your token in the "Encoded" box
3. You'll see the decoded header and payload
4. Change the secret to verify signature validation

---

## Next Steps (Part 5+)

Currently, JWT tokens are stored in localStorage (client-side).

**Part 5 improvements:**
- Add refresh tokens (separate token with longer expiry)
- Use httpOnly cookies (more secure than localStorage)
- Implement token rotation

This is an MVP, so the current approach is fine!

---

## Quick Reference

```
Token Creation:
  create_access_token(username) 
  → jwt.encode({"sub": username, "exp": future}, SECRET, "HS256")
  → Returns: "eyJ1c2VyIjoiand..."

Token Storage:
  localStorage.setItem('kanban_token', token)

Token Usage:
  Authorization: Bearer eyJ1c2VyIjoiand...

Token Validation:
  jwt.decode(token, SECRET, ["HS256"])
  → Returns: {"sub": "user", "exp": 1674779322}
  → Verifies: signature, expiration, format

Token Expiration:
  30 days (configurable via JWT_ALGORITHM in config.py)

Token Revocation:
  localStorage.removeItem('kanban_token')
```

That's JWT! It's secure, scalable, and perfect for modern web apps.
