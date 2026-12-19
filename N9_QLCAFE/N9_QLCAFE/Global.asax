<%@ Application Language="C#" %>
<script runat="server">
void Application_BeginRequest(object sender, EventArgs e) {
    N9_QLCAFE.CafeDemo.Start(Context);
}
void Application_Error(object sender, EventArgs e) {
    var ex = Server.GetLastError();
    if (ex != null) N9_QLCAFE.CafeLog.Error(ex);
}
</script>
