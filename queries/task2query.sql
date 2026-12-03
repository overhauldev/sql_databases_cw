ALTER TABLE Gardener
ADD COLUMN concession ENUM('none', 'senior', 'student')
NOT NULL DEFAULT 'none';