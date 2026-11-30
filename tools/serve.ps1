param([string]$Root = (Join-Path $PSScriptRoot '..\public'), [int]$Port = 8787)
# 로컬 미리보기용 정적 서버 (node·python 없이 PowerShell만으로) · /api/extract(스크린샷 판독)는 안 됨
$mime = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.css'='text/css'; '.png'='image/png'; '.jpg'='image/jpeg'; '.webp'='image/webp'; '.svg'='image/svg+xml'; '.json'='application/json' }
$l = New-Object Net.HttpListener; $l.Prefixes.Add("http://localhost:$Port/"); $l.Start()
"listening http://localhost:$Port/  (root: $Root)"
while ($l.IsListening) {
  $c = $l.GetContext(); $req = $c.Request; $res = $c.Response
  $p = [Uri]::UnescapeDataString($req.Url.AbsolutePath.TrimStart('/')); if (-not $p) { $p = 'index.html' }
  $f = Join-Path $Root $p
  if (Test-Path $f -PathType Leaf) { $bytes = [IO.File]::ReadAllBytes($f); $res.ContentType = $mime[[IO.Path]::GetExtension($f)]; $res.StatusCode = 200 }
  else { $bytes = [Text.Encoding]::UTF8.GetBytes('not found'); $res.StatusCode = 404 }
  try { $res.Headers.Add('Cache-Control', 'no-store'); $res.ContentLength64 = $bytes.Length; $res.OutputStream.Write($bytes, 0, $bytes.Length); $res.Close() } catch { try { $res.Abort() } catch {} }
}
