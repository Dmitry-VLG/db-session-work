WITH RECURSIVE employee_tree AS (
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    WHERE e.EmployeeID = 1

    UNION ALL

    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    JOIN employee_tree et ON e.ManagerID = et.EmployeeID
)
SELECT
    et.EmployeeID AS "EmployeeID",
    et.Name AS "EmployeeName",
    et.ManagerID AS "ManagerID",
    d.DepartmentName AS "DepartmentName",
    r.RoleName AS "RoleName",
    STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS "ProjectNames",
    STRING_AGG(DISTINCT t.TaskName, ', ' ORDER BY t.TaskName) AS "TaskNames"
FROM employee_tree et
JOIN Departments d ON d.DepartmentID = et.DepartmentID
JOIN Roles r ON r.RoleID = et.RoleID
LEFT JOIN Projects p ON p.DepartmentID = et.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = et.EmployeeID
GROUP BY
    et.EmployeeID,
    et.Name,
    et.ManagerID,
    d.DepartmentName,
    r.RoleName
ORDER BY et.Name;