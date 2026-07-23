# KingdomMentor — Database Entity-Relationship (ER) Diagram

> **Database Engine:** PostgreSQL (Supabase)
> **Row-Level Security:** Enabled on ALL tables (Default-Deny posture)

```mermaid
erDiagram
    users ||--o| profiles : "has profile"
    users ||--o| mentor_profiles : "has mentor details"
    users ||--o{ organizations : "owns"
    
    mentor_profiles ||--o{ programs : "creates"
    programs ||--o{ cohort_schedule : "has schedule"
    programs ||--o{ modules : "contains"
    modules ||--o{ lessons : "contains"
    lessons ||--o{ assignments : "has"
    lessons ||--o{ quizzes : "has"
    
    assignments ||--o{ submissions : "submits"
    users ||--o{ submissions : "authors"
    quizzes ||--o{ quiz_attempts : "attempts"
    users ||--o{ quiz_attempts : "takes"
    
    users ||--o{ enrollments : "enrolls"
    programs ||--o{ enrollments : "has students"
    payments ||--o| enrollments : "pays for"
    users ||--o{ payments : "makes"
    mentor_profiles ||--o{ payouts : "receives"
    
    enrollments ||--o| certificates : "issues"
    
    programs ||--o{ discussions : "hosts"
    users ||--o{ discussions : "posts"
    discussions ||--o{ comments : "has"
    users ||--o{ comments : "writes"
    
    mentor_profiles ||--o{ availability_slots : "defines"
    availability_slots ||--o{ bookings : "reserves"
    users ||--o{ bookings : "books"
    payments ||--o| bookings : "pays for"
    
    programs ||--o| live_sessions : "has session"
    bookings ||--o| live_sessions : "has consultation"
    
    users ||--o{ prayer_requests : "submits"
    prayer_requests ||--o{ prayer_responses : "receives"
    users ||--o{ prayer_responses : "responds"
    
    mentor_profiles ||--o{ products : "sells"
    products ||--o{ orders : "purchased via"
    payments ||--o| orders : "pays for"
    
    users ||--o{ events : "organizes"
    events ||--o{ ticket_tiers : "offers"
    ticket_tiers ||--o{ tickets : "issues"
    payments ||--o| tickets : "pays for"
    
    programs ||--o{ reviews : "rated in"
    users ||--o{ reviews : "writes"
    
    users ||--o{ notifications : "receives"
    users ||--o{ notification_prefs : "configures"
    users ||--o{ audit_logs : "triggers action"
```

## Core Tables Summary

| Table | Primary Key | Description | RLS Status |
|---|---|---|---|
| `users` | `id` (UUID -> auth.users) | Base user identity & primary role | Enabled |
| `profiles` | `user_id` (UUID -> users) | User display name, bio, avatar, timezone | Enabled |
| `mentor_profiles` | `user_id` (UUID -> users) | Verification status, ministry name, testimonies | Enabled |
| `organizations` | `id` (UUID) | Church/ministry/business entity | Enabled |
| `programs` | `id` (UUID) | Mentorship programs (cohort, self-paced, 1-on-1) | Enabled |
| `cohort_schedule` | `id` (UUID) | Weekly recurring session slots | Enabled |
| `enrollments` | `id` (UUID) | Student program enrollments & status | Enabled |
| `payments` | `id` (UUID) | Provider transactions, fees, idempotency keys | Enabled |
| `payouts` | `id` (UUID) | Mentor payout records & status | Enabled |
| `discussions` | `id` (UUID) | Mentorship community posts & testimonies | Enabled |
| `comments` | `id` (UUID) | Replies on community discussion posts | Enabled |
| `modules` | `id` (UUID) | Program curriculum modules | Enabled |
| `lessons` | `id` (UUID) | Video/audio/PDF lessons with drip timing | Enabled |
| `assignments` | `id` (UUID) | Lesson assignments & prompts | Enabled |
| `submissions` | `id` (UUID) | Student assignment submissions & grades | Enabled |
| `quizzes` | `id` (UUID) | Lesson quiz question sets (JSONB) | Enabled |
| `quiz_attempts` | `id` (UUID) | Quiz scores & pass/fail records | Enabled |
| `progress` | `id` (UUID) | Student lesson completion tracking | Enabled |
| `certificates` | `id` (UUID) | PDF certificate issue & verification code | Enabled |
| `availability_slots`| `id` (UUID) | Mentor 1-on-1 consultation slots | Enabled |
| `bookings` | `id` (UUID) | Student consultation reservations | Enabled |
| `live_sessions` | `id` (UUID) | Jitsi room IDs & recording URLs | Enabled |
| `prayer_requests` | `id` (UUID) | Platform prayer wall (anonymous option) | Enabled |
| `prayer_responses` | `id` (UUID) | Mentor responses to prayer requests | Enabled |
| `products` | `id` (UUID) | Digital store products (eBooks, templates) | Enabled |
| `orders` | `id` (UUID) | Store digital product purchases | Enabled |
| `events` | `id` (UUID) | Events (online, in-person, hybrid) | Enabled |
| `ticket_tiers` | `id` (UUID) | Event ticket tiers & pricing | Enabled |
| `tickets` | `id` (UUID) | Purchased event tickets & check-in timestamps | Enabled |
| `reviews` | `id` (UUID) | Student ratings (1-5 stars) & reviews | Enabled |
| `notifications` | `id` (UUID) | Multi-channel user notifications & read status | Enabled |
| `notification_prefs`| `(user_id, category, channel)` | Per-category user notification opt-ins | Enabled |
| `audit_logs` | `id` (UUID) | Admin & financial action audit trail | Enabled |
| `roles` | `id` (UUID) | Granular permission definitions | Enabled |
