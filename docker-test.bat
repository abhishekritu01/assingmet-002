@echo off
REM Quick test script for Windows to run inside Docker container

echo ==========================================
echo Testing Invoice and Payment Models
echo ==========================================
echo.

echo Running automated tests...
docker-compose exec web rails runner test_models.rb

echo.
echo ==========================================
echo Test completed!
echo ==========================================
pause

