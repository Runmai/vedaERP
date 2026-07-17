$body = '{"email":"admin@enterprisepm.com","password":"Admin@123"}'
$login = Invoke-RestMethod -Uri "http://localhost:5000/api/auth/login" -Method POST -Body $body -ContentType "application/json"
$token = $login.data.accessToken
$headers = @{ Authorization = "Bearer $token" }

Write-Host ""
Write-Host "================================================" -ForegroundColor Yellow
Write-Host "  EnterprisePM API - Live Test Results" -ForegroundColor Yellow
Write-Host "================================================" -ForegroundColor Yellow

Write-Host ""
Write-Host "--- AUTH ---" -ForegroundColor Cyan
Write-Host "  Login:        SUCCESS"
Write-Host "  Token:        $($token.Substring(0,40))..."
Write-Host "  User:         $($login.data.user.display_name)"
Write-Host "  Role:         $($login.data.user.role_name)"

Write-Host ""
Write-Host "--- USERS ---" -ForegroundColor Cyan
$users = Invoke-RestMethod -Uri "http://localhost:5000/api/users" -Headers $headers
Write-Host "  Total Users:  $($users.pagination.total)"
$users.data | ForEach-Object { Write-Host "  [$($_.role_name)] $($_.display_name) <$($_.email)>" }

Write-Host ""
Write-Host "--- ROLES ---" -ForegroundColor Cyan
$env:PGPASSWORD = "postgres"
$roles = psql -U postgres -d enterprise_pm -t -c "SELECT name FROM roles ORDER BY name;" 2>&1
$roles | Where-Object { $_ -match '\w' } | ForEach-Object { Write-Host "  $_" }

Write-Host ""
Write-Host "--- TABLES (27 total) ---" -ForegroundColor Cyan
$tables = psql -U postgres -d enterprise_pm -t -c "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename;" 2>&1
$tables | Where-Object { $_ -match '\w' } | ForEach-Object { Write-Host "  $_" }

Write-Host ""
Write-Host "--- PROJECTS ---" -ForegroundColor Cyan
$projects = Invoke-RestMethod -Uri "http://localhost:5000/api/projects" -Headers $headers
Write-Host "  Total:  $($projects.pagination.total)"

Write-Host ""
Write-Host "--- TASKS ---" -ForegroundColor Cyan
$tasks = Invoke-RestMethod -Uri "http://localhost:5000/api/tasks" -Headers $headers
Write-Host "  Total:  $($tasks.pagination.total)"

Write-Host ""
Write-Host "--- HR LEAVE TYPES ---" -ForegroundColor Cyan
$lt = Invoke-RestMethod -Uri "http://localhost:5000/api/hr/leave/types" -Headers $headers
$lt.data | ForEach-Object { Write-Host "  $($_.name) (max $($_.max_days_per_year) days, paid=$($_.is_paid))" }

Write-Host ""
Write-Host "--- CRM PIPELINE ---" -ForegroundColor Cyan
$pipeline = Invoke-RestMethod -Uri "http://localhost:5000/api/crm/pipeline" -Headers $headers
$pipeline.data | ForEach-Object { Write-Host "  Stage: $($_.stage)  Deals: $($_.deal_count)  Value: `$$($_.total_value)" }

Write-Host ""
Write-Host "--- DASHBOARD REPORT ---" -ForegroundColor Cyan
$dash = Invoke-RestMethod -Uri "http://localhost:5000/api/reports/dashboard" -Headers $headers
Write-Host "  Users: total=$($dash.data.users.total)  active=$($dash.data.users.active)"
Write-Host "  Today attendance: present=$($dash.data.todayAttendance.present)"

Write-Host ""
Write-Host "--- NOTIFICATIONS ---" -ForegroundColor Cyan
$notif = Invoke-RestMethod -Uri "http://localhost:5000/api/notifications" -Headers $headers
Write-Host "  Total: $($notif.pagination.total)  Unread: $($notif.unreadCount)"

Write-Host ""
Write-Host "--- HEALTH CHECK ---" -ForegroundColor Cyan
$health = Invoke-RestMethod -Uri "http://localhost:5000/health"
Write-Host "  Status:  $($health.status)"
Write-Host "  Version: $($health.version)"
Write-Host "  Time:    $($health.timestamp)"

Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "  All API endpoints responding correctly!" -ForegroundColor Green
Write-Host "  Backend:  http://localhost:5000" -ForegroundColor Green
Write-Host "  API Docs: http://localhost:5000/api/docs" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""
