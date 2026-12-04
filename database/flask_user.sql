-- Create a user for the Flask application.
CREATE USER 'mks_user'@'127.0.0.1'
IDENTIFIED BY 'mks_user';

-- Allow the application to read and modify its records.
GRANT SELECT, INSERT, UPDATE, DELETE
ON mykitchenspace.*
TO 'mks_user'@'127.0.0.1';

-- Verify the assigned permissions.
SHOW GRANTS FOR 'mks_user'@'127.0.0.1';