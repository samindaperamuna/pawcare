# 🐾 PawCare Backend

Spring Boot 3.2 · PostgreSQL 15 · RabbitMQ · JWT + OAuth2

---

## 🏗️ Architecture Overview

```
Flutter App
    │
    ▼
REST API (Spring Boot 3)
    │  JWT / OAuth2 (Google, GitHub, Facebook)
    ▼
┌───────────────────────────────────────┐
│  Modules                              │
│  auth · pets · vets · appointments    │
│  vaccines · medical                   │
└───────────────┬───────────────────────┘
                │
        ┌───────┴──────┐
        ▼              ▼
  PostgreSQL      RabbitMQ
  (JPA + Flyway)  (Topic Exchange)
  (Envers audit)       │
  (Soft delete)   ┌────┴────────────────┐
                  ▼         ▼           ▼
              Email       SMS          Push
           (SendGrid)  (Twilio)    (FCM)
```

---

## 🚀 Quick Start

### Option 1 — Docker Compose (recommended)

```bash
# Start PostgreSQL + RabbitMQ
docker compose up -d

# Run the app
./mvnw spring-boot:run
```

### Option 2 — Manual

```bash
# 1. Start PostgreSQL 15
# 2. Start RabbitMQ with management plugin
# 3. Set environment variables (see below)
# 4. Run
./mvnw spring-boot:run
```

---

## 🐳 docker-compose.yml

```yaml
version: '3.8'
services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: pawcare
      POSTGRES_USER: pawcare
      POSTGRES_PASSWORD: pawcare
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

  rabbitmq:
    image: rabbitmq:3.13-management-alpine
    ports:
      - "5672:5672"     # AMQP
      - "15672:15672"   # Management UI (guest/guest)
    environment:
      RABBITMQ_DEFAULT_USER: guest
      RABBITMQ_DEFAULT_PASS: guest

volumes:
  pgdata:
```

---

## 🔑 Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DB_HOST` | PostgreSQL host | `localhost` |
| `DB_PORT` | PostgreSQL port | `5432` |
| `DB_NAME` | Database name | `pawcare` |
| `DB_USER` | DB username | `pawcare` |
| `DB_PASS` | DB password | `pawcare` |
| `RABBIT_HOST` | RabbitMQ host | `localhost` |
| `RABBIT_USER` | RabbitMQ user | `guest` |
| `RABBIT_PASS` | RabbitMQ password | `guest` |
| `JWT_SECRET` | HS256 secret (min 32 chars) | **set in prod!** |
| `GOOGLE_CLIENT_ID` | Google OAuth2 client ID | — |
| `GOOGLE_CLIENT_SECRET` | Google OAuth2 client secret | — |
| `GITHUB_CLIENT_ID` | GitHub OAuth2 client ID | — |
| `GITHUB_CLIENT_SECRET` | GitHub OAuth2 client secret | — |
| `FACEBOOK_CLIENT_ID` | Facebook App ID | — |
| `FACEBOOK_CLIENT_SECRET` | Facebook App Secret | — |
| `MAIL_HOST` | SMTP host | `smtp.gmail.com` |
| `MAIL_USER` | SMTP username | — |
| `MAIL_PASS` | SMTP password | — |
| `TWILIO_SID` | Twilio Account SID | — |
| `TWILIO_TOKEN` | Twilio Auth Token | — |
| `TWILIO_FROM` | Twilio sender number | — |
| `FCM_CREDENTIALS_PATH` | Firebase service account JSON path | — |
| `OAUTH2_REDIRECT_URI` | Flutter deep link URI | `pawcare://oauth2/callback` |

---

## 📡 API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/v1/auth/register` | ❌ | Register with email/password |
| POST | `/api/v1/auth/login` | ❌ | Login |
| POST | `/api/v1/auth/refresh` | ❌ | Refresh access token |
| POST | `/api/v1/auth/logout` | ✅ | Logout (revoke tokens) |
| GET | `/api/v1/auth/oauth2/authorize/{provider}` | ❌ | Start OAuth2 flow |
| GET | `/api/v1/pets` | ✅ | List my pets |
| POST | `/api/v1/pets` | ✅ | Add a pet |
| GET | `/api/v1/pets/{id}` | ✅ | Get pet details |
| PUT | `/api/v1/pets/{id}` | ✅ | Update pet |
| DELETE | `/api/v1/pets/{id}` | ✅ | Soft-delete pet |
| GET | `/api/v1/pets/{id}/weight-history` | ✅ | Weight history |
| POST | `/api/v1/pets/{id}/weight` | ✅ | Log weight |
| GET | `/api/v1/vets` | ❌ | List vets (filter by specialty) |
| GET | `/api/v1/vets/{id}` | ❌ | Vet details |
| GET | `/api/v1/vets/{id}/available-slots?date=` | ✅ | Available booking slots |
| GET | `/api/v1/appointments` | ✅ | My appointments |
| POST | `/api/v1/appointments` | ✅ | Book appointment |
| PATCH | `/api/v1/appointments/{id}/cancel` | ✅ | Cancel |
| PATCH | `/api/v1/appointments/{id}/complete` | ✅ | Complete (vet) |
| GET | `/api/v1/pets/{petId}/vaccines` | ✅ | Vaccination records |
| POST | `/api/v1/pets/{petId}/vaccines` | ✅ | Add vaccine record |
| PUT | `/api/v1/pets/{petId}/vaccines/{id}` | ✅ | Update vaccine |
| GET | `/api/v1/pets/{petId}/records` | ✅ | Medical records |
| POST | `/api/v1/pets/{petId}/records` | ✅ | Add medical record |

**Swagger UI:** http://localhost:8080/swagger-ui.html
**RabbitMQ UI:** http://localhost:15672 (guest/guest)

---

## 🔌 Adding a New Notification Channel

1. Implement `NotificationChannelHandler`:
```java
@Component
public class WhatsAppChannelHandler implements NotificationChannelHandler {
    @Override public NotificationChannel supports() { return NotificationChannel.WHATSAPP; }
    @Override public void send(NotificationEvent event) { /* call WhatsApp API */ }
}
```
2. Add `WHATSAPP` to the `NotificationChannel` enum
3. Add queue + binding in `RabbitMQConfig`
4. Add routing key in `application.yml`
5. Create `WhatsAppConsumer` with `@RabbitListener`

That's it — zero changes to existing code.

---

## 🗄️ Data Layer

| Strategy | Applied to |
|----------|-----------|
| Spring Data JPA Auditing (`created_by`, `updated_by`, `created_at`, `updated_at`) | **All entities** |
| Soft delete (`deleted_at`, `deleted_by`) | **All entities** (except `NotificationLog`) |
| Hibernate Envers full history | `Pet`, `Appointment`, `VaccineRecord`, `MedicalRecord` |
| Flyway versioned migrations | All schema changes |

---

## 🏗️ Build for Production

```bash
./mvnw clean package -DskipTests
java -jar target/pawcare-backend-1.0.0.jar
```
