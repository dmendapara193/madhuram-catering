
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AdminLogin.aspx.cs"
    Inherits="MadhuramCatering.Admin.AdminLogin" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Login - Madhuram Catering</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link href="../Styles/Style.css" rel="stylesheet" />
</head>

<body>

    <form id="form1" runat="server">

        <div class="login-container">

            <div class="login-logo">
                <h2>Madhuram Catering</h2>
                <p class="login-subtitle">Welcome Back!</p>
                <p class="login-description">
                    Login to continue to your account
                </p>
            </div>

            <asp:Label ID="lblMessage" runat="server"
                CssClass="login-message">
            </asp:Label>

            <div class="form-group">

                <label for="txtUsername">Username</label>

                <asp:TextBox ID="txtUsername" runat="server"
                    CssClass="form-control"
                    placeholder="Enter your username">
                </asp:TextBox>

                <asp:RequiredFieldValidator
                    ID="rfvUsername"
                    runat="server"
                    ControlToValidate="txtUsername"
                    ErrorMessage="Username is required."
                    CssClass="field-error"
                    Display="Dynamic"
                    ValidationGroup="LoginGroup">
                </asp:RequiredFieldValidator>

            </div>

            <div class="form-group">

                <label for="txtPassword">Password</label>

                <asp:TextBox ID="txtPassword" runat="server"
                    TextMode="Password"
                    CssClass="form-control"
                    placeholder="Enter your password">
                </asp:TextBox>

                <asp:RequiredFieldValidator
                    ID="rfvPassword"
                    runat="server"
                    ControlToValidate="txtPassword"
                    ErrorMessage="Password is required."
                    CssClass="field-error"
                    Display="Dynamic"
                    ValidationGroup="LoginGroup">
                </asp:RequiredFieldValidator>

            </div>

            <asp:Button ID="btnLogin" runat="server"
                Text="Login"
                CssClass="login-submit"
                OnClick="btnLogin_Click"
                ValidationGroup="LoginGroup" />

            <div class="login-links">

                <asp:HyperLink ID="lnkHome" runat="server"
                    NavigateUrl="~/Customer/Home.aspx">
                    &#8592; Back to Home
                </asp:HyperLink>

            </div>

        </div>

    </form>

</body>
</html>
