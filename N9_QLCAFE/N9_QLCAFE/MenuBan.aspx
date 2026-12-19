<%@ Page Language="C#" EnableViewState="false" %>
<!doctype html><html lang="vi"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="no-referrer"><meta name="robots" content="noindex,nofollow">
<title>Gọi món tại bàn · Mộc Café</title><link rel="stylesheet" href="Content/cafe-sales.css?v=1"></head>
<body class="sale-page"><main id="guestSales">
<header><img src="Content/moc-logo-v2.svg" alt="" width="46" height="46"><div><small>MỘC CAFÉ</small><h1 id="guestTitle">Thực đơn</h1></div></header>
<p id="saleState" role="status">Đang mở thực đơn…</p><div id="saleBody"></div>
<dialog id="saleDialog" class="sale-dialog" aria-labelledby="saleTitle"></dialog>
</main><script src="Scripts/cafe-sales.js?v=1"></script></body></html>
