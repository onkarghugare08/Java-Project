#!/usr/bin/env bash
# End-to-end smoke test against the running Docker stack.
#   docker compose up -d --build
#   bash tests/smoke-test.sh            (or BASE_URL=http://host:port bash tests/smoke-test.sh)
# Creates a throwaway donor account and deletes it at the end.
set -u
BASE=${BASE_URL:-http://localhost:8080}
EMAIL="smoke-$(date +%s)@example.com"
PHONE="9$(date +%s | tail -c 10)"
JAR=$(mktemp); PASS=0; FAIL=0
trap 'rm -f "$JAR"; docker compose exec -T database psql -q -U postgres -d ngo_system -c "delete from register where email='"'"'$EMAIL'"'"'" >/dev/null 2>&1' EXIT

check() {  # check "name" expected actual
    if [ "$2" = "$3" ]; then PASS=$((PASS+1)); echo "  ok    $1"
    else FAIL=$((FAIL+1)); echo "  FAIL  $1 (expected $2, got $3)"; fi
}
code()     { curl -s -o /dev/null -w '%{http_code}' -b "$JAR" -c "$JAR" "$BASE$1"; }
redirect() { curl -s -o /dev/null -w '%{redirect_url}' -b "$JAR" -c "$JAR" "$@" | sed "s#^$BASE##"; }
token()    { curl -s -b "$JAR" -c "$JAR" "$BASE/$1" | grep -o 'name="csrf" value="[^"]*"' | head -1 | sed 's/.*value="//;s/"$//'; }
header()   { curl -s -D - -o /dev/null "$BASE$1" | tr -d '\r' | grep -i "^$2:" | cut -d' ' -f2-; }

echo "Frontend (static files from Nginx)"
check "about page"              200 "$(code /about.html)"
check "stylesheet"              200 "$(code /assets/css/savepoor.css)"
check "stylesheet is cached"    "max-age=604800" "$(header /assets/css/savepoor.css Cache-Control | head -1)"
check "no Nginx version leaked" "nginx" "$(header /about.html Server)"

echo "Backend (pages through the proxy)"
check "home page"               200 "$(code /)"
check "donor sign-in page"      200 "$(code /User_login.jsp)"
check "unknown page is 404"     404 "$(code /does-not-exist.jsp)"
check "clickjacking header"     DENY "$(header / X-Frame-Options)"
check "staff page needs login"  /login.jsp "$(redirect "$BASE/Admin_Foodlisting_view.jsp")"
check "donor page needs login"  /User_login.jsp "$(redirect "$BASE/food_listing.jsp")"
check "post without CSRF token is refused" /login.jsp \
      "$(redirect "$BASE/Login" -d 'btn_save=Login&txt_email=admin@gmail.com&txt_pass=1234')"

echo "Donor journey (backend + database)"
T=$(token User_registration.jsp)
check "register"  /User_login.jsp "$(redirect "$BASE/Registration" --data-urlencode "csrf=$T" \
      -d "btn_save=Signup&txt_fnum=1&txt_owner=Smoke+Test&txt_name=Home&txt_add=Pune&txt_dist=Pune&txt_tal=Haveli&txt_num=$PHONE&txt_password=smoke-pass-123" \
      --data-urlencode "txt_email=$EMAIL")"
T=$(token User_login.jsp)
check "wrong password refused" /User_login.jsp "$(redirect "$BASE/UserLogin" --data-urlencode "csrf=$T" \
      -d "btn_save=Login&txt_pass=wrong-password" --data-urlencode "txt_email=$EMAIL")"
T=$(token User_login.jsp)
check "sign in"   /food_listing.jsp "$(redirect "$BASE/UserLogin" --data-urlencode "csrf=$T" \
      -d "btn_save=Login&txt_pass=smoke-pass-123" --data-urlencode "txt_email=$EMAIL")"
check "my food listings" 200 "$(code /User_Foodlist.jsp)"
check "donor blocked from staff pages" /login.jsp "$(redirect "$BASE/Admin_Payments_view.jsp")"

echo "Network isolation"
docker compose exec -T frontend sh -c 'nc -z -w 3 database 5432' >/dev/null 2>&1
check "frontend cannot reach database" 1 "$?"
docker compose exec -T database sh -c 'wget -q -T 3 -O /dev/null http://example.com' >/dev/null 2>&1
check "database has no internet" 1 "$?"

echo; echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
