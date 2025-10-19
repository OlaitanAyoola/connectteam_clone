# Architecture Overview

## System Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Client Layer                          │
├──────────────────────────┬──────────────────────────────────┤
│   React Web App          │   React Native Mobile App        │
│   (Port 5173)            │   (iOS/Android)                  │
└──────────────┬───────────┴──────────────┬───────────────────┘
               │                          │
               └──────────┬───────────────┘
                          │ HTTPS/WSS
               ┌──────────▼───────────┐
               │   Nginx Reverse      │
               │   Proxy (Port 80)    │
               └──────────┬───────────┘
                          │
               ┌──────────▼───────────┐
               │   NestJS Backend     │
               │   API (Port 3000)    │
               └──────────┬───────────┘
                          │
         ┌────────────────┼────────────────┐
         │                │                │
    ┌────▼─────┐   ┌─────▼──────┐   ┌────▼─────┐
    │PostgreSQL│   │   Redis    │   │   S3     │
    │(Port 5432│   │(Port 6379) │   │ Storage  │
    └──────────┘   └────────────┘   └──────────┘
```

## Backend Architecture (NestJS)

### Layered Architecture

```
┌─────────────────────────────────────────────────┐
│              Controllers Layer                   │  ← HTTP Routes
│  (Handle Requests, Validation, Response)        │
├─────────────────────────────────────────────────┤
│               Services Layer                     │  ← Business Logic
│  (Business Logic, Workflows, Orchestration)     │
├─────────────────────────────────────────────────┤
│             Repositories Layer                   │  ← Data Access
│  (Database Operations, Queries)                 │
├─────────────────────────────────────────────────┤
│              Database Layer                      │  ← Persistence
│  (PostgreSQL + Prisma ORM)                      │
└─────────────────────────────────────────────────┘
```

### Module Structure

```
backend/
├── src/
│   ├── app.module.ts               # Root module
│   ├── main.ts                     # Entry point
│   │
│   ├── modules/
│   │   ├── auth/                   # Authentication & Authorization
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── strategies/
│   │   │   │   ├── jwt.strategy.ts
│   │   │   │   └── local.strategy.ts
│   │   │   └── guards/
│   │   │       ├── jwt-auth.guard.ts
│   │   │       └── roles.guard.ts
│   │   │
│   │   ├── employees/              # F001: Employee Directory
│   │   │   ├── employees.controller.ts
│   │   │   ├── employees.service.ts
│   │   │   ├── employees.repository.ts
│   │   │   ├── dto/
│   │   │   └── entities/
│   │   │
│   │   ├── timeclock/              # F002: Time Clock
│   │   ├── pto/                    # F003: PTO Management
│   │   ├── scheduling/             # F008: Scheduling
│   │   ├── announcements/          # F007: Announcements
│   │   ├── analytics/              # Reporting & Analytics
│   │   └── notifications/          # Email/Push Notifications
│   │
│   ├── common/                     # Shared utilities
│   │   ├── decorators/
│   │   ├── filters/
│   │   ├── interceptors/
│   │   ├── pipes/
│   │   └── utils/
│   │
│   ├── config/                     # Configuration
│   │   ├── database.config.ts
│   │   ├── jwt.config.ts
│   │   └── app.config.ts
│   │
│   └── database/                   # Database setup
│       ├── prisma.service.ts
│       └── migrations/
```

## Frontend Architecture (React)

### Component Architecture

```
frontend-web/
├── src/
│   ├── App.tsx
│   ├── main.tsx
│   │
│   ├── components/                 # Reusable UI components
│   │   ├── ui/                     # Basic UI elements
│   │   │   ├── Button/
│   │   │   ├── Card/
│   │   │   ├── Input/
│   │   │   └── Modal/
│   │   │
│   │   ├── layout/                 # Layout components
│   │   │   ├── Header/
│   │   │   ├── Sidebar/
│   │   │   └── Footer/
│   │   │
│   │   └── shared/                 # Shared business components
│   │       ├── EmployeeCard/
│   │       ├── TimeClockWidget/
│   │       └── PTOCalendar/
│   │
│   ├── features/                   # Feature-specific components
│   │   ├── employees/              # F001
│   │   │   ├── components/
│   │   │   ├── hooks/
│   │   │   └── pages/
│   │   ├── timeclock/              # F002
│   │   ├── pto/                    # F003
│   │   └── scheduling/             # F008
│   │
│   ├── pages/                      # Page components (routing)
│   │   ├── DashboardPage.tsx
│   │   ├── EmployeesPage.tsx
│   │   ├── TimeClockPage.tsx
│   │   └── SchedulingPage.tsx
│   │
│   ├── store/                      # State management
│   │   ├── store.ts
│   │   ├── slices/
│   │   │   ├── authSlice.ts
│   │   │   ├── employeesSlice.ts
│   │   │   └── timeclockSlice.ts
│   │   └── hooks.ts
│   │
│   ├── services/                   # API services
│   │   ├── api.ts                  # Axios instance
│   │   ├── authService.ts
│   │   ├── employeesService.ts
│   │   └── timeclockService.ts
│   │
│   ├── hooks/                      # Custom hooks
│   │   ├── useAuth.ts
│   │   ├── useDebounce.ts
│   │   └── useLocalStorage.ts
│   │
│   ├── utils/                      # Utility functions
│   │   ├── formatters.ts
│   │   ├── validators.ts
│   │   └── constants.ts
│   │
│   └── types/                      # TypeScript types
│       ├── employee.types.ts
│       ├── timeclock.types.ts
│       └── api.types.ts
```

## Database Schema (Simplified)

```sql
-- Core Tables

users (id, email, password_hash, role, created_at)
  ↓
employees (id, user_id, first_name, last_name, department_id, hire_date)
  ↓
├── time_entries (id, employee_id, clock_in, clock_out, location)
│
├── pto_requests (id, employee_id, start_date, end_date, status, type)
│
├── pto_balances (id, employee_id, available, pending, used)
│
└── schedules (id, employee_id, shift_start, shift_end, week_of)

departments (id, name, manager_id)

announcements (id, title, content, created_by, expires_at)
```

## Security Architecture

### Authentication Flow

```
1. User Login
   ↓
2. Backend validates credentials
   ↓
3. Generate JWT Access Token (15 min) + Refresh Token (7 days)
   ↓
4. Store tokens in HttpOnly cookies (web) or Secure Storage (mobile)
   ↓
5. Client includes token in Authorization header
   ↓
6. Backend validates token on each request
   ↓
7. Token expires → Use refresh token to get new access token
```

### Authorization (RBAC)

```
Roles:
├── SUPER_ADMIN       # Full system access
├── ADMIN             # Company-wide management
├── MANAGER           # Team management
└── EMPLOYEE          # Self-service only

Permissions:
├── employees:read
├── employees:write
├── timeclock:read
├── timeclock:write
├── pto:approve
└── schedules:manage
```

## API Design

### RESTful Endpoints

```
Authentication:
POST   /api/auth/login
POST   /api/auth/register
POST   /api/auth/refresh
POST   /api/auth/logout

Employees (F001):
GET    /api/employees
GET    /api/employees/:id
POST   /api/employees
PUT    /api/employees/:id
DELETE /api/employees/:id
GET    /api/employees/search?q=john&department=sales

Time Clock (F002):
POST   /api/timeclock/clock-in
POST   /api/timeclock/clock-out
GET    /api/timeclock/entries
GET    /api/timeclock/entries/:id
PUT    /api/timeclock/entries/:id

PTO (F003):
GET    /api/pto/requests
POST   /api/pto/requests
PUT    /api/pto/requests/:id
GET    /api/pto/balance/:employeeId
GET    /api/pto/calendar

Scheduling (F008):
GET    /api/schedules
POST   /api/schedules
PUT    /api/schedules/:id
GET    /api/schedules/week/:date
```

## Deployment Architecture

### Production Environment

```
┌─────────────────────────────────────────────┐
│          AWS/Azure Cloud                     │
│                                             │
│  ┌─────────────────────────────────────┐   │
│  │  CloudFront CDN / Azure CDN          │   │
│  └──────────────┬──────────────────────┘   │
│                 │                           │
│  ┌──────────────▼──────────────────────┐   │
│  │  Load Balancer (ALB/App Gateway)     │   │
│  └──────────────┬──────────────────────┘   │
│                 │                           │
│     ┌───────────┴───────────┐              │
│     │                       │              │
│  ┌──▼────┐             ┌───▼───┐          │
│  │  EC2  │             │  EC2  │          │
│  │ App 1 │             │ App 2 │          │
│  └───┬───┘             └───┬───┘          │
│      │                     │              │
│      └──────────┬──────────┘              │
│                 │                         │
│  ┌──────────────▼──────────────────────┐  │
│  │  RDS PostgreSQL (Multi-AZ)          │  │
│  └─────────────────────────────────────┘  │
│                                           │
│  ┌─────────────────────────────────────┐  │
│  │  ElastiCache Redis (Cluster)         │  │
│  └─────────────────────────────────────┘  │
│                                           │
│  ┌─────────────────────────────────────┐  │
│  │  S3 / Azure Blob Storage             │  │
│  └─────────────────────────────────────┘  │
└───────────────────────────────────────────┘
```

## Technology Decisions

### Why NestJS?
- **Structure:** Built-in architecture patterns
- **TypeScript:** Type safety out of the box
- **Scalability:** Modular design
- **Testing:** Excellent testing tools
- **Documentation:** Auto-generated API docs

### Why PostgreSQL?
- **ACID compliance:** Critical for payroll/HR data
- **Relational data:** Complex relationships between entities
- **JSON support:** Flexible for non-structured data
- **Performance:** Excellent for reads and writes
- **Reliability:** Industry-standard for business applications

### Why React + React Native?
- **Code sharing:** Share business logic between web and mobile
- **Performance:** Virtual DOM and optimizations
- **Ecosystem:** Massive library ecosystem
- **Developer experience:** Hot reload, devtools
- **Community:** Large community, easy to find developers

### Why Redis?
- **Speed:** In-memory caching (sub-millisecond)
- **Sessions:** Distributed session storage
- **Real-time:** Pub/Sub for real-time features
- **Queues:** Job queue with BullMQ

## Performance Considerations

### Backend Optimization
- **Database indexing** on frequently queried fields
- **Connection pooling** for database connections
- **Caching** with Redis (reduce DB queries)
- **Pagination** for large result sets
- **Eager loading** to prevent N+1 queries
- **Compression** (gzip) for API responses

### Frontend Optimization
- **Code splitting** by route
- **Lazy loading** for components
- **Memoization** (React.memo, useMemo)
- **Virtual scrolling** for large lists
- **Image optimization** (WebP, lazy loading)
- **Service worker** for offline support

## Monitoring & Observability

```
Logging:
├── Winston (structured logs)
├── ELK Stack (aggregation)
└── CloudWatch/Azure Monitor

Monitoring:
├── Sentry (error tracking)
├── DataDog (APM)
├── Uptime monitoring
└── Performance metrics

Alerts:
├── High error rate
├── Slow API responses
├── Database connection issues
└── High memory/CPU usage
```

---

*Last Updated: October 19, 2025*
