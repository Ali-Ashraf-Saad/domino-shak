#!/usr/bin/env bash
# Publish a versioned GitHub release without `gh`.
# Uses git for the tag check and the GitHub REST API via curl for the release.
set -euo pipefail

REPO="Ali-Ashraf-Saad/domino-shak"
TAG="${RELEASE_TAG:-v1.0.1}"
TITLE="Domino Shak $TAG"
APK="domino_shak_app/build/app/outputs/flutter-apk/app-release.apk"
SUMS="domino_shak_web/SHA256SUMS.txt"
INDEX="domino_shak_app/assets/web/index.html"

if [[ -n "${GH_TOKEN_FILE:-}" ]]; then
  TOKEN="$(cat "$GH_TOKEN_FILE")"
else
  TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
fi

if [[ -z "$TOKEN" ]]; then
  echo "Set GITHUB_TOKEN (or GH_TOKEN), or point GH_TOKEN_FILE at a file containing it." >&2
  exit 1
fi

git rev-parse -q --verify "refs/tags/$TAG" >/dev/null || { echo "Missing local tag $TAG" >&2; exit 1; }
[[ -f "$APK" ]] || { echo "Missing $APK" >&2; exit 1; }
[[ -f "$SUMS" ]] || { echo "Missing $SUMS" >&2; exit 1; }
[[ -f "$INDEX" ]] || { echo "Missing $INDEX" >&2; exit 1; }

APK_SHA="$(sha256sum "$APK" | awk '{print $1}')"
INDEX_SHA="$(sha256sum "$INDEX" | awk '{print $1}')"

read -r -d '' NOTES <<EOF || true
## Domino Shak v1.2.0

### ما الجديد مقارنة بـ 1.1.1

- نظام مكافآت جديد: مستوى كل 100 نقطة، ونقاط الفوز حسب الصعوبة — سهل 0، متوسط 15، صعب 25، متعلّم 35، وأونلاين 40.
- إصلاح عدم احتساب نقاط بعض الانتصارات بعد إعادة فتح التطبيق أو الموقع بمعرّفات ألعاب فريدة لكل جلسة.
- مكالمات صوتية أوضح: صوت الطرفين يصل، ولمبة تنوّر أثناء إرسال الصوت.
- كتم الصوت يوقف المايك فعليًا مع إمكانية فتحه من جديد. على الويب يُطلب إذن المايك مرة واحدة فقط ويُعاد استخدامه عند إلغاء الكتم.
- تلميحات صغيرة غير مزعجة على الطاولة مع خيار إيقافها من الإعدادات.
- تأكيد الشك والتخطي مقفول افتراضيًا ويمكن تفعيله من الإعدادات.
- إصلاح انزياح نافذة الدردشة على الشاشات الصغيرة.
- إظهار ورق الصفوف السابقة على الطاولة حتى في الوضع المضغوط.
- إصلاح زر الدردشة بعد نهاية اللعبة أونلاين: كان يفتح الدردشة خلف شاشة النتيجة.
- إصلاح تخطيط الرئيسية وإعدادات البوتات عند تكبير خط الهاتف (شبكة 2x2 للمستوى وهامش داخلي مناسب).
- رجوع صف الرموز التعبيرية في الدردشة كما كان.
- إصلاح التصاق وصف مستوى البوت بأزرار المستوى من الأعلى.

### Verification
- APK SHA-256: \`$APK_SHA\`
- Web \`index.html\` SHA-256: \`$INDEX_SHA\`

### Notes
Online play across different networks still requires a working TURN server or a network path that allows direct device-to-device UDP.
EOF

EXISTING="$(curl -fsS \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/repos/$REPO/releases/tags/$TAG" 2>/dev/null || true)"

if [[ -n "$EXISTING" ]]; then
  RESPONSE="$EXISTING"
  echo "Updating existing release for $TAG"
  RELEASE_ID="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])' <<<"$EXISTING")"
  PATCH_PAYLOAD="$(python3 - "$TITLE" "$NOTES" <<'PY'
import json, sys
print(json.dumps({"name": sys.argv[1], "body": sys.argv[2], "prerelease": False}))
PY
)"
  RESPONSE="$(curl -fsS -X PATCH \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "https://api.github.com/repos/$REPO/releases/$RELEASE_ID" \
    --data-binary "$PATCH_PAYLOAD")"
else
  PAYLOAD="$(python3 - "$TAG" "$TITLE" "$NOTES" <<'PY'
import json, sys
print(json.dumps({
    "tag_name": sys.argv[1],
    "name": sys.argv[2],
    "body": sys.argv[3],
    "draft": False,
    "prerelease": False,
    "generate_release_notes": False,
}))
PY
)"
  RESPONSE="$(curl -fsS -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "https://api.github.com/repos/$REPO/releases" \
    --data-binary "$PAYLOAD")"
fi

UPLOAD_URL="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["upload_url"])' <<<"$RESPONSE")"
HTML_URL="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["html_url"])' <<<"$RESPONSE")"
ASSET_IDS="$(python3 -c 'import json,sys; d=json.load(sys.stdin); print("\n".join("{} {}".format(a["name"], a["id"]) for a in d.get("assets", [])))' <<<"$RESPONSE")"

for asset in "$SUMS" "$APK"; do
  name="$(basename "$asset")"
  existing_id="$(awk -v n="$name" '$1==n{print $2}' <<<"$ASSET_IDS")"
  if [[ -n "$existing_id" ]]; then
    curl -fsS -X DELETE \
      -H "Authorization: Bearer $TOKEN" \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      "https://api.github.com/repos/$REPO/releases/assets/$existing_id" >/dev/null
    echo "Replaced $name"
  fi
  ctype="application/octet-stream"
  [[ "$name" == *.txt ]] && ctype="text/plain"
  url="${UPLOAD_URL%%\{*}?name=$name"
  curl -fsS -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    -H "Content-Type: $ctype" \
    --data-binary "@$asset" \
    "$url" >/dev/null
  echo "Uploaded $name"
done

echo "Release published: $HTML_URL"
