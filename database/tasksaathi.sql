-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS tasksaathi;
USE tasksaathi;

-- Disable safe update mode temporarily
SET SQL_SAFE_UPDATES = 0;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255),
  company_name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password VARCHAR(255),
  role VARCHAR(20)
);

-- Create tasks table with all required columns
CREATE TABLE IF NOT EXISTS tasks (
  id INT PRIMARY KEY AUTO_INCREMENT,
  task_name VARCHAR(255),
  employee_email VARCHAR(255),
  task TEXT,
  due_date DATE,
  priority VARCHAR(50),
  instructions TEXT,
  assigned_by VARCHAR(255),
  status ENUM('New', 'In Progress', 'Completed', 'Pending') DEFAULT 'Pending',
  start_date DATE,
  finish_date DATE,
  delay_reason TEXT,
  admin_id INT,
  employee_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (admin_id) REFERENCES users(id),
  FOREIGN KEY (employee_id) REFERENCES users(id)
);

-- Create task_comments table for comments
CREATE TABLE IF NOT EXISTS task_comments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  task_id INT,
  employee_id INT,
  comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
  FOREIGN KEY (employee_id) REFERENCES users(id)
);

-- Create task_attachments table for file attachments
CREATE TABLE IF NOT EXISTS task_attachments (
  id INT PRIMARY KEY AUTO_INCREMENT,
  task_id INT,
  file_name VARCHAR(255),
  file_path VARCHAR(255),
  uploaded_by INT,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
  FOREIGN KEY (uploaded_by) REFERENCES users(id)
);

-- Check if name column exists in users table and add it if it doesn't
SET @dbname = DATABASE();
SET @tablename = 'users';
SET @columnname = 'name';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (table_schema = @dbname)
      AND (table_name = @tablename)
      AND (column_name = @columnname)
  ) = 0,
  'ALTER TABLE users ADD COLUMN name VARCHAR(255) AFTER id;',
  'SELECT ''Column name already exists in users table.'' AS message;'
));
PREPARE stmt FROM @preparedStatement;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Check if company_id column exists in users table and add it if it doesn't
SET @dbname = DATABASE();
SET @tablename = 'users';
SET @columnname = 'company_id';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (table_schema = @dbname)
      AND (table_name = @tablename)
      AND (column_name = @columnname)
  ) = 0,
  'ALTER TABLE users ADD COLUMN company_id INT;',
  'SELECT ''Column company_id already exists in users table.'' AS message;'
));
PREPARE stmt FROM @preparedStatement;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Check if status column exists and needs to be updated to ENUM type
SET @dbname = DATABASE();
SET @tablename = 'tasks';
SET @columnname = 'status';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (table_schema = @dbname)
      AND (table_name = @tablename)
      AND (column_name = @columnname)
      AND DATA_TYPE != 'enum'
  ) > 0,
  'ALTER TABLE tasks MODIFY COLUMN status ENUM(''New'', ''In Progress'', ''Completed'', ''Pending'') DEFAULT ''Pending'';',
  'SELECT ''Status column is already ENUM type or does not exist.'' AS message;'
));
PREPARE stmt FROM @preparedStatement;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Update existing tasks to have proper relationships
-- Update task_name from task column if needed
UPDATE tasks SET task_name = task WHERE task_name IS NULL AND task IS NOT NULL;

-- Update employee_id based on employee_email
UPDATE tasks t
JOIN users u ON u.email = t.employee_email
SET t.employee_id = u.id
WHERE t.employee_id IS NULL;

-- Update admin_id based on assigned_by
UPDATE tasks t
JOIN users u ON u.email = t.assigned_by
SET t.admin_id = u.id
WHERE t.admin_id IS NULL;

-- Create companies table
CREATE TABLE IF NOT EXISTS companies (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create company_admins table to link admins to companies
CREATE TABLE IF NOT EXISTS company_admins (
  id INT PRIMARY KEY AUTO_INCREMENT,
  admin_id INT,
  company_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (admin_id) REFERENCES users(id),
  FOREIGN KEY (company_id) REFERENCES companies(id)
);

-- Create deleted_tasks table
CREATE TABLE IF NOT EXISTS deleted_tasks (
  id INT PRIMARY KEY AUTO_INCREMENT,
  task_id INT,
  employee_id INT,
  task_name VARCHAR(255),
  priority VARCHAR(50),
  start_date DATE,
  finish_date DATE,
  due_date DATE,
  status VARCHAR(20),
  assigned_by VARCHAR(255),
  deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (task_id) REFERENCES tasks(id),
  FOREIGN KEY (employee_id) REFERENCES users(id)
);

-- Check if the name column exists in companies table and add it if it doesn't
SET @dbname = DATABASE();
SET @tablename = 'companies';
SET @columnname = 'name';
SET @preparedStatement = (SELECT IF(
  (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE
      (table_schema = @dbname)
      AND (table_name = @tablename)
      AND (column_name = @columnname)
  ) = 0,
  'ALTER TABLE companies ADD COLUMN name VARCHAR(255) NOT NULL;',
  'SELECT ''Column name already exists in companies table.'' AS message;'
));
PREPARE stmt FROM @preparedStatement;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Insert default company if it doesn't exist
INSERT IGNORE INTO companies (id, name) VALUES (1, 'Default Company');

-- Update existing users to have a default company
UPDATE users SET company_id = 1 WHERE company_id IS NULL;

-- Link existing admin users to the default company
INSERT INTO company_admins (admin_id, company_id)
SELECT id, 1 FROM users WHERE role = 'admin' AND id NOT IN (SELECT admin_id FROM company_admins);

-- Re-enable safe update mode
SET SQL_SAFE_UPDATES = 1;