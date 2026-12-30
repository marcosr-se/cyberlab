s=$(samba-tool domain passwordsettings show 2>/dev/null)
v() { echo "$s" | sed -n "s/^$1.*: *//p" | head -1; }
[ -n "$s" ] || { echo "I cannot read the settings. Does samba still work?"; exit 1; }
[ "$(v 'Minimum password length')" -ge 14 ] || { echo "A password can still have $(v 'Minimum password length') characters."; exit 1; }
[ "$(v 'Password complexity')" = on ] || { echo "Complexity has to stay on."; exit 1; }
[ "$(v 'Maximum password age')" = 0 ] || { echo "Passwords still end after $(v 'Maximum password age') days, for no reason."; exit 1; }
[ "$(v 'Account lockout threshold')" = 10 ] || { echo "How many mistakes close an account? Now it says $(v 'Account lockout threshold'), and 0 means never."; exit 1; }
[ "$(v 'Account lockout duration')" = 15 ] || { echo "The account must open again after 15 minutes. Now it says $(v 'Account lockout duration')."; exit 1; }
[ "$(v 'Reset account lockout after')" = 15 ] || { echo "The mistakes must be forgotten after 15 minutes. Now it says $(v 'Reset account lockout after')."; exit 1; }
if samba-tool user create lab-short 'Lamp-77-ab' >/dev/null 2>&1; then samba-tool user delete lab-short >/dev/null 2>&1; echo "The settings look right, but the domain has accepted a password of 10 characters."; exit 1; fi
echo "The domain has just refused a short password. The rule is not only on paper."
