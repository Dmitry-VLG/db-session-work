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
),
direct_subordinates AS (
    SELECT
        ManagerID,
        COUNT(*) AS total_subordinates
    FROM Employees
    WHERE ManagerID IS NOT NULL
    GROUP BY ManagerID
)
SELECT
    et.EmployeeID AS "EmployeeID",
    et.Name AS "EmployeeName",
    et.ManagerID AS "ManagerID",
    d.DepartmentName AS "DepartmentName",
    r.RoleName AS "RoleName",
    STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS "ProjectNames",
    STRING_AGG(DISTINCT t.TaskName, ', ' ORDER BY t.TaskName) AS "TaskNames",
    COUNT(DISTINCT t.TaskID) AS "TotalTasks",
    COALESCE(ds.total_subordinates, 0) AS "TotalSubordinates"
FROM employee_tree et
JOIN Departments d ON d.DepartmentID = et.DepartmentID
JOIN Roles r ON r.RoleID = et.RoleID
LEFT JOIN Projects p ON p.DepartmentID = et.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = et.EmployeeID
LEFT JOIN direct_subordinates ds ON ds.ManagerID = et.EmployeeID
GROUP BY
    et.EmployeeID,
    et.Name,
    et.ManagerID,
    d.DepartmentName,
    r.RoleName,
    ds.total_subordinates
ORDER BY et.Name;