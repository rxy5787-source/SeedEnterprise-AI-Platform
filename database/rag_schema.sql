
CREATE TABLE IF NOT EXISTS library (
    id INTEGER PRIMARY KEY, tenant INTEGER NOT NULL, owner INTEGER NOT NULL,
    name TEXT NOT NULL, UNIQUE(tenant, owner, name)
);
CREATE TABLE IF NOT EXISTS document (
    id INTEGER PRIMARY KEY, library_id INTEGER NOT NULL REFERENCES library(id),
    name TEXT NOT NULL, content TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS chunk (
    document_id INTEGER NOT NULL REFERENCES document(id),
    number INTEGER NOT NULL, start_char INTEGER NOT NULL, end_char INTEGER NOT NULL,
    embedding TEXT NOT NULL, PRIMARY KEY(document_id, number)
);

