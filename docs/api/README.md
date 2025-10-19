# API Documentation

## Base URL
```
Development: http://localhost:3000/api
Production: https://api.yourapp.com/api
```

## Authentication

All API requests (except authentication endpoints) require a valid JWT token in the Authorization header.

```http
Authorization: Bearer <your-jwt-token>
```

---

## Authentication Endpoints

### POST /auth/register
Register a new user account.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "StrongPassword123!",
  "firstName": "John",
  "lastName": "Doe",
  "companyName": "Acme Corp"
}
```

**Response:** `201 Created`
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "role": "ADMIN"
  },
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### POST /auth/login
Authenticate user and receive tokens.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "StrongPassword123!"
}
```

**Response:** `200 OK`
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "role": "ADMIN"
  },
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### POST /auth/refresh
Refresh access token using refresh token.

**Request Body:**
```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:** `200 OK`
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### POST /auth/logout
Invalidate refresh token.

**Request Body:**
```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:** `200 OK`

---

## Employee Endpoints (F001)

### GET /employees
Get all employees with optional filtering and pagination.

**Query Parameters:**
- `page` (number, default: 1)
- `limit` (number, default: 20)
- `search` (string) - Search by name or email
- `department` (string) - Filter by department
- `status` (string) - Filter by status (ACTIVE, INACTIVE)

**Example:**
```http
GET /api/employees?page=1&limit=20&search=john&department=sales
```

**Response:** `200 OK`
```json
{
  "data": [
    {
      "id": "uuid",
      "firstName": "John",
      "lastName": "Doe",
      "email": "john.doe@example.com",
      "phone": "+1-555-0123",
      "department": {
        "id": "uuid",
        "name": "Sales"
      },
      "position": "Sales Manager",
      "hireDate": "2023-01-15",
      "status": "ACTIVE",
      "profilePhoto": "https://..."
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "totalPages": 8
  }
}
```

### GET /employees/:id
Get a single employee by ID.

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phone": "+1-555-0123",
  "department": {
    "id": "uuid",
    "name": "Sales"
  },
  "position": "Sales Manager",
  "hireDate": "2023-01-15",
  "birthDate": "1990-05-20",
  "address": "123 Main St, City, State 12345",
  "status": "ACTIVE",
  "profilePhoto": "https://...",
  "emergencyContact": {
    "name": "Jane Doe",
    "phone": "+1-555-0124",
    "relationship": "Spouse"
  }
}
```

### POST /employees
Create a new employee.

**Request Body:**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phone": "+1-555-0123",
  "departmentId": "uuid",
  "position": "Sales Manager",
  "hireDate": "2023-01-15",
  "birthDate": "1990-05-20",
  "address": "123 Main St, City, State 12345"
}
```

**Response:** `201 Created`

### PUT /employees/:id
Update an employee.

**Request Body:** (partial update supported)
```json
{
  "position": "Senior Sales Manager",
  "phone": "+1-555-9999"
}
```

**Response:** `200 OK`

### DELETE /employees/:id
Soft delete an employee (sets status to INACTIVE).

**Response:** `200 OK`

---

## Time Clock Endpoints (F002)

### POST /timeclock/clock-in
Clock in for an employee.

**Request Body:**
```json
{
  "employeeId": "uuid",
  "location": {
    "latitude": 40.7128,
    "longitude": -74.0060
  },
  "notes": "Starting morning shift"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "employeeId": "uuid",
  "clockIn": "2025-10-19T08:00:00Z",
  "clockOut": null,
  "location": {
    "latitude": 40.7128,
    "longitude": -74.0060
  },
  "status": "CLOCKED_IN"
}
```

### POST /timeclock/clock-out
Clock out for an employee.

**Request Body:**
```json
{
  "timeEntryId": "uuid",
  "notes": "Finished shift"
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "employeeId": "uuid",
  "clockIn": "2025-10-19T08:00:00Z",
  "clockOut": "2025-10-19T17:00:00Z",
  "totalHours": 9.0,
  "breakMinutes": 60,
  "regularHours": 8.0,
  "overtimeHours": 1.0,
  "status": "CLOCKED_OUT"
}
```

### GET /timeclock/entries
Get time entries with filtering.

**Query Parameters:**
- `employeeId` (uuid)
- `startDate` (ISO 8601)
- `endDate` (ISO 8601)
- `page` (number)
- `limit` (number)

**Example:**
```http
GET /api/timeclock/entries?employeeId=uuid&startDate=2025-10-01&endDate=2025-10-31
```

**Response:** `200 OK`
```json
{
  "data": [
    {
      "id": "uuid",
      "employee": {
        "id": "uuid",
        "firstName": "John",
        "lastName": "Doe"
      },
      "clockIn": "2025-10-19T08:00:00Z",
      "clockOut": "2025-10-19T17:00:00Z",
      "totalHours": 9.0,
      "regularHours": 8.0,
      "overtimeHours": 1.0
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 50
  }
}
```

### GET /timeclock/status/:employeeId
Get current clock-in status for an employee.

**Response:** `200 OK`
```json
{
  "status": "CLOCKED_IN",
  "currentEntry": {
    "id": "uuid",
    "clockIn": "2025-10-19T08:00:00Z",
    "elapsedHours": 3.5
  }
}
```

---

## PTO Endpoints (F003)

### POST /pto/requests
Submit a PTO request.

**Request Body:**
```json
{
  "employeeId": "uuid",
  "startDate": "2025-11-01",
  "endDate": "2025-11-05",
  "type": "VACATION",
  "reason": "Family vacation",
  "halfDay": false
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "employee": {
    "id": "uuid",
    "firstName": "John",
    "lastName": "Doe"
  },
  "startDate": "2025-11-01",
  "endDate": "2025-11-05",
  "totalDays": 5,
  "type": "VACATION",
  "status": "PENDING",
  "requestedAt": "2025-10-19T10:00:00Z"
}
```

### GET /pto/requests
Get PTO requests with filtering.

**Query Parameters:**
- `employeeId` (uuid)
- `status` (PENDING, APPROVED, DENIED)
- `startDate` (ISO 8601)
- `endDate` (ISO 8601)

**Response:** `200 OK`

### PUT /pto/requests/:id/approve
Approve a PTO request (Manager/Admin only).

**Response:** `200 OK`

### PUT /pto/requests/:id/deny
Deny a PTO request (Manager/Admin only).

**Request Body:**
```json
{
  "reason": "Insufficient coverage during requested dates"
}
```

**Response:** `200 OK`

### GET /pto/balance/:employeeId
Get PTO balance for an employee.

**Response:** `200 OK`
```json
{
  "employeeId": "uuid",
  "available": 120,
  "pending": 40,
  "used": 40,
  "total": 160,
  "accrualRate": 3.33,
  "byType": {
    "VACATION": {
      "available": 80,
      "used": 20
    },
    "SICK": {
      "available": 40,
      "used": 20
    }
  }
}
```

---

## Common Response Codes

- `200 OK` - Request successful
- `201 Created` - Resource created
- `400 Bad Request` - Invalid request data
- `401 Unauthorized` - Missing or invalid authentication
- `403 Forbidden` - Insufficient permissions
- `404 Not Found` - Resource not found
- `409 Conflict` - Resource conflict (e.g., duplicate email)
- `422 Unprocessable Entity` - Validation errors
- `500 Internal Server Error` - Server error

## Error Response Format

```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": [
    {
      "field": "email",
      "message": "Email is already in use"
    }
  ]
}
```

---

*Full API documentation available at: `/api/docs` (Swagger UI)*

*Last Updated: October 19, 2025*
