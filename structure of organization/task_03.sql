WITH RECURSIVE manager_subordinates AS (
    SELECT
        m.EmployeeID AS manager_id,
        e.EmployeeID AS subordinate_id
    FROM Employees m
    JOIN Roles r ON r.RoleID = m.RoleID
    JOIN Employees e ON e.ManagerID = m.EmployeeID
    WHERE r.RoleName = 'Менеджер'

    UNION ALL

    SELECT
        ms.manager_id,
        e.EmployeeID AS subordinate_id
    FROM manager_subordinates ms
    JOIN Employees e ON e.ManagerID = ms.subordinate_id
),
subordinate_counts AS (
    SELECT
        manager_id,
        COUNT(DISTINCT subordinate_id) AS total_subordinates
    FROM manager_subordinates
    GROUP BY manager_id
)
SELECT
    e.EmployeeID AS "EmployeeID",
    e.Name AS "EmployeeName",
    e.ManagerID AS "ManagerID",
    d.DepartmentName AS "DepartmentName",
    r.RoleName AS "RoleName",
    STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS "ProjectNames",
    STRING_AGG(DISTINCT t.TaskName, ', ' ORDER BY t.TaskName) AS "TaskNames",
    sc.total_subordinates AS "TotalSubordinates"
FROM Employees e
JOIN subordinate_counts sc ON sc.manager_id = e.EmployeeID
JOIN Departments d ON d.DepartmentID = e.DepartmentID
JOIN Roles r ON r.RoleID = e.RoleID
LEFT JOIN Projects p ON p.DepartmentID = e.DepartmentID
LEFT JOIN Tasks t ON t.AssignedTo = e.EmployeeID
WHERE r.RoleName = 'Менеджер'
  AND sc.total_subordinates > 0
GROUP BY
    e.EmployeeID,
    e.Name,
    e.ManagerID,
    d.DepartmentName,
    r.RoleName,
    sc.total_subordinates
ORDER BY e.Name;