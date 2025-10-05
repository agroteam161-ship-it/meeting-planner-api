# Meeting Planner API

A FastAPI-based service for planning meetings and generating AI-powered email drafts with PostgreSQL and Redis.

## Features

- **Availability Slots**: Find available 30-minute meeting slots considering busy times, lunch breaks, weekends, and timezone constraints
- **AI Email Drafts**: Generate professional meeting proposal emails with built-in prompt injection protection
- **Webhook Processing**: Handle email responses to automatically create meetings
- **Idempotency**: Prevent duplicate processing of webhook requests
- **Background Tasks**: Process email sending and meeting creation asynchronously
- **Comprehensive Testing**: Full test coverage including integration tests

## Architecture

- **API**: FastAPI with automatic OpenAPI documentation
- **Database**: PostgreSQL with SQLAlchemy ORM and Alembic migrations
- **Cache**: Redis for caching availability data and Celery task queue
- **Background Tasks**: Celery for async email sending and meeting creation
- **Containerization**: Docker Compose for easy deployment

## Quick Start

### Prerequisites

- Docker and Docker Compose
- Make (optional, for using Makefile commands)

### Running the Application

1. **Start all services:**
   ```bash
   make up
   # or
   docker-compose up -d
   ```

2. **Run database migrations:**
   ```bash
   make migrate
   # or
   docker-compose exec api alembic upgrade head
   ```

3. **Access the API:**
   - API Documentation: http://localhost:8000/docs
   - Health Check: http://localhost:8000/health

### Development Commands

```bash
# Start services
make up

# Stop services
make down

# Run tests
make test

# Run linting
make lint

# Format code
make format

# View logs
make logs

# Access database
make db

# Access Redis
make redis

# Clean up
make clean
```

## API Endpoints

### 1. Get Available Slots

```http
GET /api/v1/availability?from=2024-01-15T09:00:00&to=2024-01-15T17:00:00&attendees=user1@example.com,user2@example.com&organizer_tz=UTC
```

**Response:**
```json
{
  "slots": [
    {
      "start": "2024-01-15T09:00:00",
      "end": "2024-01-15T09:30:00"
    },
    {
      "start": "2024-01-15T14:00:00",
      "end": "2024-01-15T14:30:00"
    }
  ]
}
```

### 2. Create AI Draft

```http
POST /api/v1/drafts
Content-Type: application/json

{
  "subject": "Project Discussion",
  "attendees": ["user1@example.com", "user2@example.com"],
  "organizer_tz": "UTC"
}
```

**Response:**
```json
{
  "id": 1,
  "thread_id": "uuid-string",
  "subject": "Project Discussion",
  "body_plain": "Hi user1@example.com, user2@example.com,\n\nI hope this email finds you well...",
  "state": "draft",
  "created_at": "2024-01-15T10:00:00"
}
```

### 3. Send Draft

```http
POST /api/v1/drafts/1/send
Content-Type: application/json

{
  "attendees": ["user1@example.com", "user2@example.com"]
}
```

### 4. Webhook Handler

```http
POST /api/v1/webhooks/email
Content-Type: application/json

{
  "thread_id": "uuid-string",
  "sender_email": "user1@example.com",
  "message_text": "I can meet on 2025-10-05 10:30 PT",
  "received_at": "2024-01-15T10:30:00"
}
```

## Business Rules

### Availability Rules
- **Duration**: 30-minute meeting slots
- **Lunch Break**: Excluded 13:00-14:00 in organizer timezone
- **Weekends**: Excluded in attendees' timezones
- **Buffer**: 10-minute buffer before/after meetings
- **Rounding**: Slots start at 5-minute intervals
- **Maximum**: Returns 3-4 available slots

### AI Email Generation
- **Prompt Injection Protection**: Automatically detects and sanitizes malicious input
- **Content Extraction**: Safely extracts dates/times from potentially harmful text
- **Professional Format**: Generates clean, professional meeting proposals

### Idempotency
- **Webhook Protection**: Uses `threadId + startUTC` as idempotency key
- **Duplicate Prevention**: Prevents processing the same response multiple times
- **TTL**: Idempotency keys expire after 24 hours

## Database Schema

### Core Tables
- `users`: User accounts and roles
- `accounts`: OAuth provider accounts (Google/Outlook)
- `oauth_tokens`: Encrypted OAuth tokens
- `meetings`: Scheduled meetings with external IDs
- `drafts`: AI-generated email drafts
- `messages`: Email and webhook messages
- `audit_log`: Action logging for compliance
- `idempotency_keys`: Webhook idempotency protection
- `preferences`: User timezone and work hour preferences

## Testing

The project includes comprehensive tests:

- **Unit Tests**: Individual service and component testing
- **Integration Tests**: End-to-end workflow testing
- **Idempotency Tests**: Duplicate request handling
- **Security Tests**: Prompt injection protection

Run tests:
```bash
make test
# or
docker-compose exec api pytest tests/ -v
```

## Configuration

Environment variables (see `app/config.py`):

```bash
# Database
DATABASE_URL=postgresql://postgres:postgres@postgres:5432/meeting_planner

# Redis
REDIS_URL=redis://redis:6379/0

# Celery
CELERY_BROKER_URL=redis://redis:6379/0
CELERY_RESULT_BACKEND=redis://redis:6379/0

# API Settings
API_V1_PREFIX=/api/v1
SECRET_KEY=your-secret-key-here

# Meeting Settings
MEETING_DURATION_MINUTES=30
BUFFER_MINUTES=10
LUNCH_START_HOUR=13
LUNCH_END_HOUR=14
SLOT_ROUNDING_MINUTES=5
```

## Production Considerations

1. **Security**: Update `SECRET_KEY` and configure proper CORS origins
2. **Database**: Use connection pooling and read replicas
3. **Redis**: Configure persistence and clustering
4. **Monitoring**: Add logging, metrics, and health checks
5. **Scaling**: Use multiple Celery workers and load balancing
6. **External APIs**: Implement proper Google/Outlook/Zoom integrations

## Development

### Project Structure
```
├── app/
│   ├── api/           # API endpoints
│   ├── services/      # Business logic
│   ├── models.py      # Database models
│   ├── schemas.py     # Pydantic schemas
│   ├── config.py      # Configuration
│   ├── database.py    # Database connection
│   ├── celery_app.py  # Celery configuration
│   ├── tasks.py       # Background tasks
│   └── main.py        # FastAPI app
├── alembic/           # Database migrations
├── tests/             # Test suite
├── docker-compose.yml # Container orchestration
├── Dockerfile         # Container definition
├── Makefile          # Development commands
└── requirements.txt   # Python dependencies
```

### Adding New Features

1. **Models**: Add to `app/models.py`
2. **Migrations**: Run `make migration msg="description"`
3. **Services**: Add business logic to `app/services/`
4. **API**: Add endpoints to `app/api/`
5. **Tests**: Add tests to `tests/`
6. **Tasks**: Add background tasks to `app/tasks.py`

## License

MIT License - see LICENSE file for details.
