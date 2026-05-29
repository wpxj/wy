Deno.serve(async (req: Request) => {
  const url = new URL(req.url);
  const token = url.searchParams.get('token');

  const HTML_HEADERS = { 'Content-Type': 'text/html; charset=UTF-8' };

  if (!token) {
    return new Response(buildErrorPage('\u65e0\u6548\u7684\u62a5\u544a\u94fe\u63a5'), { headers: HTML_HEADERS });
  }

  try {
    const supabaseUrl = 'https://fmdhjgnyilcoaifcbabh.supabase.co';
    const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZtZGhqZ255aWxjb2FpZmNiYWJoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI4NTc1MjYsImV4cCI6MjA4ODQzMzUyNn0.rACq1n87C5d2ajQOJfWppqzvzC6ooLftS0pD-dG-wqA';

    const response = await fetch(
      `${supabaseUrl}/rest/v1/health_reports?access_token=eq.${token}&select=*`,
      {
        headers: {
          'apikey': supabaseAnonKey,
          'Authorization': `Bearer ${supabaseAnonKey}`,
        },
      }
    );

    if (!response.ok) {
      return new Response(buildErrorPage('\u62a5\u544a\u4e0d\u5b58\u5728\u6216\u5df2\u8fc7\u671f'), { headers: HTML_HEADERS });
    }

    const reports = await response.json();
    if (reports.length === 0) {
      return new Response(buildErrorPage('\u62a5\u544a\u4e0d\u5b58\u5728\u6216\u5df2\u8fc7\u671f'), { headers: HTML_HEADERS });
    }

    return new Response(buildReportPage(reports[0]), { headers: HTML_HEADERS });

  } catch (e) {
    return new Response(buildErrorPage('\u52a0\u8f7d\u5931\u8d25\uff0c\u8bf7\u7a0d\u540e\u91cd\u8bd5'), { headers: HTML_HEADERS });
  }
});

function buildErrorPage(message: string): string {
  return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>\u5065\u5eb7\u62a5\u544a</title>
<style>
  body {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
    background: #0D2818;
    color: #fff;
    display: flex;
    align-items: center;
    justify-content: center;
    min-height: 100vh;
    margin: 0;
    padding: 20px;
    text-align: center;
  }
  .error { color: #e57373; font-size: 16px; }
</style>
</head>
<body><div class="error">${message}</div></body>
</html>`;
}

function buildReportPage(report: any): string {
  const data = report.data;
  const typeLabel = report.type === 'weekly' ? '\u4e00\u5468' : '\u6bcf\u65e5';
  const startDate = report.start_date;
  const endDate = report.end_date;
  const createdAt = report.created_at ? new Date(report.created_at).toLocaleString('zh-CN') : '--';

  return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>\u5065\u5eb7\u62a5\u544a</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
    background: #0D2818; color: #fff; min-height: 100vh; padding: 20px;
  }
  .container { max-width: 480px; margin: 0 auto; }
  .header { text-align: center; padding: 30px 0 20px; }
  .header .title { font-size: 24px; font-weight: 600; color: #fff; }
  .header .subtitle { font-size: 14px; color: rgba(255,255,255,0.6); margin-top: 8px; }
  .cards { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-top: 20px; }
  .card {
    background: rgba(255,255,255,0.08); border-radius: 16px;
    padding: 20px 16px; text-align: center; backdrop-filter: blur(10px);
  }
  .card .icon { font-size: 32px; margin-bottom: 8px; }
  .card .label { font-size: 13px; color: rgba(255,255,255,0.6); }
  .card .value { font-size: 28px; font-weight: 700; color: #4CAF50; margin: 6px 0; }
  .card .unit { font-size: 13px; color: rgba(255,255,255,0.5); }
  .card .trend { font-size: 12px; color: rgba(255,255,255,0.5); margin-top: 4px; }
  .footer { text-align: center; padding: 30px 0; color: rgba(255,255,255,0.4); font-size: 13px; }
</style>
</head>
<body>
<div class="container">
  <div class="header">
    <div class="title">${typeLabel}\u5065\u5eb7\u62a5\u544a</div>
    <div class="subtitle">${startDate} ~ ${endDate}</div>
  </div>
  <div class="cards">
    <div class="card"><div class="icon">\u{1F463}</div><div class="label">\u65e5\u5747\u6b65\u6570</div><div class="value">${formatNum(data.steps)}</div><div class="unit">\u6b65</div><div class="trend">${data.stepsTrend || '--'}</div></div>
    <div class="card"><div class="icon">\u{1F4A7}</div><div class="label">\u65e5\u5747\u996e\u6c34</div><div class="value">${formatNum(data.water)}</div><div class="unit">ml</div><div class="trend">\u5b8c\u6210\u7387 ${data.waterPercent || '--'}%</div></div>
    <div class="card"><div class="icon">\u{1F319}</div><div class="label">\u65e5\u5747\u7761\u7720</div><div class="value">${data.sleep || '--'}</div><div class="unit">\u5c0f\u65f6</div><div class="trend">${data.sleepQuality || '--'}</div></div>
    <div class="card"><div class="icon">\u2764\uFE0F</div><div class="label">\u5e73\u5747\u5fc3\u7387</div><div class="value">${data.heartRate || '--'}</div><div class="unit">bpm</div><div class="trend">${data.heartRateRange || '--'}</div></div>
    <div class="card"><div class="icon">\u2696\uFE0F</div><div class="label">\u5f53\u524d\u4f53\u91cd</div><div class="value">${data.weight || '--'}</div><div class="unit">kg</div><div class="trend">${data.weightChange || '--'}</div></div>
    <div class="card"><div class="icon">\u2B50</div><div class="label">\u7efc\u5408\u8bc4\u5206</div><div class="value">${data.score || '--'}</div><div class="unit">\u5206</div><div class="trend">${data.scoreLevel || '--'}</div></div>
  </div>
  <div class="footer">\u9ec4\u7cbe\u5065\u5eb7 \u00b7 \u5b88\u62a4\u5bb6\u4eba<br>\u62a5\u544a\u751f\u6210\u4e8e ${createdAt}</div>
</div>
</body>
</html>`;
}

function formatNum(num: any): string {
  if (num === null || num === undefined) return '--';
  const n = Number(num);
  if (isNaN(n)) return '--';
  if (n >= 10000) return (n / 10000).toFixed(1) + '\u4e07';
  if (n >= 1000) return n.toLocaleString('zh-CN');
  return n.toString();
}