# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
# API Only Rails Application

This is a Rails API-only application that provides user authentication and session management.

## Ruby version
- Rub y 3.4.4
- Rails 8.0.2

## System dependencies
- SQLite3
- bcrypt for password hashing

## Setup

1. Install dependencies:
```bash
bundle install
```

2. Create and setup database:
```bash
rails db:create
rails db:migrate
```

3. Start the server:
```bash
rails server
```

## API Documentation

### Base URL
```
http://localhost:3000
```

### Authentication
This API uses cookie-based session authentication. After signing in, the session cookie will be automatically included in subsequent requests.

### Rate Limiting
- Sign in endpoint is rate limited to 10 attempts per 3 minutes

---

## Endpoints

### 1. Sign Up
**POST** `/users`

Create a new user account with first name and last name.

**Request Body:**
```json
{
  "email_address": "user@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "first_name": "John",
  "last_name": "Doe"
}
```

**Response (201 Created):**
```json
{
  "message": "User created successfully",
  "user": {
    "id": 1,
    "email_address": "user@example.com",
    "first_name": "John",
    "last_name": "Doe"
  }
}
```

**Error Response (422 Unprocessable Entity):**
```json
{
  "errors": ["First name can't be blank", "Last name can't be blank"]
}
```

**Note:** Names are automatically normalized (capitalized properly) and email addresses are converted to lowercase.
```

---

### 2. Sign In
**POST** `/sessions`

Sign in with email and password.

**Request Body:**
```json
{
  "email_address": "user@example.com",
  "password": "password123"
}
```

**Response (200 OK):**
```json
{
  "message": "Signed in successfully",
  "user": {
    "id": 1,
    "email_address": "user@example.com"
  }
}
```

**Error Response (401 Unauthorized):**
```json
{
  "error": "Invalid email address or password"
}
```

**Rate Limit Response (429 Too Many Requests):**
```json
{
  "error": "Too many attempts. Try again later."
}
```

---

### 3. Sign Out
**DELETE** `/sessions`

Sign out and terminate the current session.

**Response (200 OK):**
```json
{
  "message": "Signed out successfully"
}
```

---

### 4. List All Users (Admin Only)
**GET** `/users`

Retrieve a list of all registered users. This endpoint is intended for administrative purposes only.

**Response (200 OK):**
```json
{
  "users": [
    {
      "id": 1,
      "email_address": "john@example.com",
      "first_name": "John",
      "last_name": "Doe",
      "created_at": "2025-07-15T18:48:32.468Z"
    },
    {
      "id": 2,
      "email_address": "jane@example.com",
      "first_name": "Jane",
      "last_name": "Smith",
      "created_at": "2025-07-15T18:55:18.363Z"
    }
  ]
}
```

**Note:** Password information is automatically excluded from all responses for security.

---

### 5. Protected Endpoints
All other endpoints require authentication. If not authenticated:

**Error Response (401 Unauthorized):**
```json
{
  "error": "Authentication required"
}
```

---

## Testing with Postman

1. **Sign Up**: POST to `/users` with email, password, first_name, and last_name
2. **Sign In**: POST to `/sessions` with credentials
3. **Access Protected Routes**: Session cookie will be automatically included
4. **List Users (Admin)**: GET to `/users` to see all registered users
5. **Sign Out**: DELETE to `/sessions`

## Security Features

- **Password Hashing**: Uses bcrypt for secure password storage
- **Rate Limiting**: Prevents brute force attacks on sign in
- **Session Management**: Secure cookie-based sessions
- **CORS Support**: Configured for cross-origin requests
- **Input Validation**: Email uniqueness, password length, and required name fields
- **Data Normalization**: Automatic email lowercase conversion and name capitalization
- **Secure JSON**: Password hashes are automatically excluded from all API responses
