<%@ Page Title="Customer Login" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CustomerLogin.aspx.cs" Inherits="MadhuramCatering.Customer.CustomerLogin" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <section class="account-page">
        <div class="account-card">
            <h1>Customer Login</h1>
            <p>Sign in to continue with your catering booking.</p>
            <asp:Label ID="lblMessage" runat="server" CssClass="account-message" />
            <div class="account-field"><label for="txtEmail">Email</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" MaxLength="254" CssClass="account-input" /></div>
            <div class="account-field"><label for="txtPassword">Password</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="account-input" /></div>
            <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="account-submit" OnClick="btnLogin_Click" />
            <p class="account-switch">New customer? <a href="CustomerRegister.aspx">Create an account</a></p>
        </div>
    </section>
</asp:Content>
