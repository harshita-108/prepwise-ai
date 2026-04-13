-- UUID extension enable karo
CREATE EXTENSION IF NOT EXISTS 'pgcrypto';

-- ── TABLE 1: users ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
email TEXT UNIQUE NOT NULL,
name TEXT,
avatar_url TEXT,
plan TEXT DEFAULT 'free',
created_at TIMESTAMPTZ DEFAULT now(),
last_seen TIMESTAMPTZ
);

-- ── TABLE 2: sessions ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS sessions (
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
user_id UUID REFERENCES users(id) ON DELETE CASCADE,
role TEXT NOT NULL,
difficulty TEXT NOT NULL,
topic TEXT,
status TEXT DEFAULT 'active',
overall_score FLOAT,
model_used TEXT,
created_at TIMESTAMPTZ DEFAULT now(),
completed_at TIMESTAMPTZ
);

-- ── TABLE 3: questions ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS questions (
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
question_text TEXT NOT NULL,
order_index INT,
is_followup BOOLEAN DEFAULT false,
created_at TIMESTAMPTZ DEFAULT now()
);

-- ── TABLE 4: answers ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS answers (
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
question_id UUID REFERENCES questions(id) ON DELETE CASCADE,
user_id UUID REFERENCES users(id),
answer_text TEXT NOT NULL,
input_method TEXT DEFAULT 'text',
score_clarity FLOAT,
score_depth FLOAT,
score_structure FLOAT,
score_keywords FLOAT,
overall_score FLOAT,
feedback_strength TEXT,
feedback_weakness TEXT,
improved_hint TEXT,
raw_llm_response JSONB,
processing_time_ms INT,
created_at TIMESTAMPTZ DEFAULT now()
);

-- ── TABLE 5: training_data ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS training_data (
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
answer_id UUID REFERENCES answers(id),
role TEXT,
question_text TEXT,
answer_text TEXT,
score_json JSONB,
human_verified BOOLEAN DEFAULT false,
created_at TIMESTAMPTZ DEFAULT now()
);

-- ── INDEXES ─────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_sessions_user_id
ON sessions(user_id);

CREATE INDEX IF NOT EXISTS idx_questions_session_id
ON questions(session_id);

CREATE INDEX IF NOT EXISTS idx_answers_user_id
ON answers(user_id);

CREATE INDEX IF NOT EXISTS idx_answers_question_id
ON answers(question_id);

-- ── DONE ────────────────────────────────────────────────────────-- Note: RLS Supabase ke liye hai, local Docker ke liye nahi-- Production pe Supabase mein RLS separately lagana hog