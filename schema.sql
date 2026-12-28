CREATE TABLE libraries (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    sigla_suffix VARCHAR(20) NOT NULL UNIQUE,
    address VARCHAR(255) NOT NULL,
    latitude NUMERIC(9,6) NOT NULL,
    longitude NUMERIC(9,6) NOT NULL,
    email VARCHAR(255),
    CONSTRAINT chk_library_latitude
        CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_library_longitude
        CHECK (longitude BETWEEN -180 AND 180)
);

CREATE TABLE phones (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES libraries(id) ON DELETE CASCADE,
    phone_number VARCHAR(30) NOT NULL,
    purpose TEXT,
    display_order SMALLINT NOT NULL DEFAULT 1,
    CONSTRAINT uq_library_phone UNIQUE (library_id, phone_number),
    CONSTRAINT chk_phone_order CHECK (display_order > 0)
);

CREATE TABLE social_links (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES libraries(id) ON DELETE CASCADE,
    platform VARCHAR(20) NOT NULL,
    display_name VARCHAR(150) NOT NULL,
    url TEXT NOT NULL,
    CONSTRAINT chk_social_platform CHECK (platform IN ('vk', 'max'))
);

CREATE TABLE weekly_schedule (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES libraries(id) ON DELETE CASCADE,
    weekday_from SMALLINT NOT NULL,
    weekday_to SMALLINT NOT NULL,
    opens_at TIME NOT NULL,
    closes_at TIME NOT NULL,
    CONSTRAINT chk_weekday_from CHECK (weekday_from BETWEEN 1 AND 7),
    CONSTRAINT chk_weekday_to CHECK (weekday_to BETWEEN 1 AND 7),
    CONSTRAINT chk_weekday_range CHECK (weekday_from <= weekday_to),
    CONSTRAINT chk_open_close CHECK (opens_at < closes_at)
);

CREATE TABLE sanitary_days (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES libraries(id) ON DELETE CASCADE,
    weekday SMALLINT NOT NULL,
    occurrence SMALLINT NOT NULL,
    description TEXT NOT NULL,
    affects_open_status BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_sanitary_weekday CHECK (weekday BETWEEN 1 AND 7),
    CONSTRAINT chk_sanitary_occurrence
        CHECK (occurrence IN (-1, 1, 2, 3, 4, 5))
);

CREATE TABLE schedule_exceptions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    library_id INTEGER NOT NULL REFERENCES libraries(id) ON DELETE CASCADE,
    exception_date DATE NOT NULL,
    is_closed BOOLEAN NOT NULL,
    opens_at TIME,
    closes_at TIME,
    description TEXT,
    CONSTRAINT uq_library_exception_date UNIQUE (library_id, exception_date),
    CONSTRAINT chk_exception_times CHECK (
        (is_closed = TRUE AND opens_at IS NULL AND closes_at IS NULL)
        OR
        (is_closed = FALSE AND opens_at IS NOT NULL
         AND closes_at IS NOT NULL AND opens_at < closes_at)
    )
);

CREATE INDEX idx_phones_library_id ON phones(library_id);
CREATE INDEX idx_social_links_library_id ON social_links(library_id);
CREATE INDEX idx_weekly_schedule_library_id ON weekly_schedule(library_id);
CREATE INDEX idx_sanitary_days_library_id ON sanitary_days(library_id);
CREATE INDEX idx_schedule_exceptions_library_date
    ON schedule_exceptions(library_id, exception_date);