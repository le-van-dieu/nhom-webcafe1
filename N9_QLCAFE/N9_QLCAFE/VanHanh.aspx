<%@ Page Title="Vận hành quán" Language="C#" MasterPageFile="~/Site.Master" %>
<asp:Content runat="server" ContentPlaceHolderID="HeadContent">
    <link rel="stylesheet" href="Content/van-hanh.css?v=2" />
</asp:Content>
<asp:Content runat="server" ContentPlaceHolderID="MainContent">
    <section class="ops" id="ops">
        <header class="op-head"><div><small>MỘC CAFÉ &nbsp; / &nbsp; VẬN HÀNH</small><h1 id="opTitle">Quầy pha chế</h1></div>
        <div class="op-actions"><span id="fresh" class="muted"></span><button type="button" data-act="refresh" class="soft">Làm mới</button></div></header>
        <nav id="opNav"></nav>
        <div id="opAlert" role="status" hidden></div>
        <div id="opBody">Đang tải dữ liệu…</div>
        <dialog id="opDialog" aria-labelledby="dialogTitle"></dialog>
    </section>
    <script src="Scripts/qrcode.js"></script>
    <script src="Scripts/cafe-ops.js?v=3"></script>
</asp:Content>
