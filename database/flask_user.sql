-- Create a user for the Flask application.
CREATE USER 'mks_app'@'127.0.0.1'
IDENTIFIED BY 'mks_app';

-- Allow the application to read and modify its records.
GRANT SELECT, INSERT, UPDATE, DELETE
ON mykitchenspace.*
TO 'mks_app'@'127.0.0.1';

-- Verify the assigned permissions.
SHOW GRANTS FOR 'mks_app'@'127.0.0.1';