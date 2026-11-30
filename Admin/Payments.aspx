
<%@ Page Title="Payments Management" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Payments.aspx.cs" Inherits="MadhuramCatering.Admin.Payments" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="payments-page">

        <div class="payments-header">
            <div>
                <h2>Payments Management</h2>
                <p>Record manual payments against bookings. This page does not process online payments.</p>
            </div>
        </div>

        <div class="payments-panel">
            <div class="payments-panel-header"><h3>Record a Payment</h3></div>
            <div class="payments-search">
                <asp:TextBox ID="txtBookingId" runat="server" CssClass="payments-input" TextMode="Number" placeholder="Booking ID" />
                <asp:TextBox ID="txtAmount" runat="server" CssClass="payments-input" TextMode="Number" placeholder="Amount" />
                <asp:DropDownList ID="ddlMethod" runat="server" CssClass="payments-select">
                    <asp:ListItem Text="Cash" Value="Cash" />
                    <asp:ListItem Text="UPI" Value="UPI" />
                    <asp:ListItem Text="Card" Value="Card" />
                    <asp:ListItem Text="Bank Transfer" Value="Bank Transfer" />
                    <asp:ListItem Text="Other" Value="Other" />
                </asp:DropDownList>
                <asp:DropDownList ID="ddlNewPaymentStatus" runat="server" CssClass="payments-select">
                    <asp:ListItem Text="Completed" Value="Completed" />
                    <asp:ListItem Text="Pending" Value="Pending" />
                    <asp:ListItem Text="Failed" Value="Failed" />
                    <asp:ListItem Text="Refunded" Value="Refunded" />
                </asp:DropDownList>
                <asp:Button ID="btnRecordPayment" runat="server" Text="Record Payment" CssClass="payments-btn" OnClick="btnRecordPayment_Click" />
            </div>
            <p>Only select Completed after you have verified receipt. Use the booking ID shown in Booking Management.</p>
        </div>

        <div class="payments-summary">

            <div class="payments-card">
                <div class="payments-card-icon">₹</div>
                <div>
                    <p>Completed Payments</p>
                    <h3><asp:Label ID="lblTotalRevenue" runat="server" Text="₹0"></asp:Label></h3>
                </div>
            </div>

            <div class="payments-card">
                <div class="payments-card-icon">✓</div>
                <div>
                    <p>Completed Payments</p>
                    <h3><asp:Label ID="lblCompletedPayments" runat="server" Text="0"></asp:Label></h3>
                </div>
            </div>

            <div class="payments-card">
                <div class="payments-card-icon">◷</div>
                <div>
                    <p>Pending Payments</p>
                    <h3><asp:Label ID="lblPendingPayments" runat="server" Text="0"></asp:Label></h3>
                </div>
            </div>

            <div class="payments-card">
                <div class="payments-card-icon">↩</div>
                <div>
                    <p>Refunded Payments</p>
                    <h3><asp:Label ID="lblRefundedPayments" runat="server" Text="0"></asp:Label></h3>
                </div>
            </div>

        </div>

        <div class="payments-panel">

            <div class="payments-panel-header">
                <h3>Payment Transactions</h3>
            </div>

            <div class="payments-search">

                <asp:TextBox ID="txtSearch" runat="server"
                    CssClass="payments-input"
                    placeholder="Search by payment ID or customer name">
                </asp:TextBox>

                <asp:DropDownList ID="ddlPaymentStatus" runat="server"
                    CssClass="payments-select">
                    <asp:ListItem Text="All Status" Value="All"></asp:ListItem>
                    <asp:ListItem Text="Completed" Value="Completed"></asp:ListItem>
                    <asp:ListItem Text="Pending" Value="Pending"></asp:ListItem>
                    <asp:ListItem Text="Failed" Value="Failed"></asp:ListItem>
                    <asp:ListItem Text="Refunded" Value="Refunded"></asp:ListItem>
                </asp:DropDownList>

                <asp:Button ID="btnSearch" runat="server"
                    Text="Search"
                    CssClass="payments-btn"
                    OnClick="btnSearch_Click" />

                <asp:Button ID="btnReset" runat="server"
                    Text="Reset"
                    CssClass="payments-reset"
                    OnClick="btnReset_Click" />

            </div>

            <div class="payments-table-wrapper">

                <asp:GridView ID="gvPayments" runat="server"
                    CssClass="admin-table payments-table"
                    AutoGenerateColumns="False"
                    GridLines="None"
                    EmptyDataText="No payment records found."
                    OnRowCommand="gvPayments_RowCommand">

                    <Columns>

                        <asp:BoundField DataField="PaymentID" HeaderText="Payment ID" />

                        <asp:BoundField DataField="CustomerName" HeaderText="Customer Name" />

                        <asp:BoundField DataField="BookingID" HeaderText="Booking ID" />

                        <asp:BoundField DataField="PaymentDate" HeaderText="Payment Date"
                            DataFormatString="{0:dd MMM yyyy}" />

                        <asp:BoundField DataField="Amount" HeaderText="Amount"
                            DataFormatString="₹{0:N2}" />

                        <asp:BoundField DataField="PaymentMethod" HeaderText="Payment Method" />

                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <span class='<%# "payment-status " + Eval("Status").ToString().ToLower() %>'>
                                    <%# Eval("Status") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Action">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnView" runat="server"
                                    Text="View"
                                    CssClass="payment-view-btn"
                                    CommandName="ViewPayment"
                                    CommandArgument='<%# Eval("PaymentID") %>'>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

            <asp:Label ID="lblPaymentMessage" runat="server"
                CssClass="payments-message">
            </asp:Label>

        </div>

    </div>

</asp:Content>
