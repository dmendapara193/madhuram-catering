<%@ Page Title="Terms & Conditions" Language="C#" MasterPageFile="~/Site.Master" %>

<asp:Content ID="TermsContent" ContentPlaceHolderID="MainContent" runat="server">
    <section class="terms-page">
        <h1>Terms &amp; Conditions</h1>
        <p>Please read these terms before submitting a catering booking request.</p>

        <ol>
            <li>
                <strong>Owner confirmation:</strong> Submitting a booking sends a request to Madhuram Catering. The request remains pending until the owner reviews and approves it. Your order is confirmed only after that approval, and its status will be updated in My Bookings.
            </li>
            <li>
                <strong>Offline payment only:</strong> Payments are arranged and collected offline directly by Madhuram Catering. This website does not accept or process online payments. Please coordinate payment with the owner after your booking is confirmed.
            </li>
            <li>
                <strong>Fixed prices:</strong> Package prices shown on the website are fixed. Please do not bargain or request a reduction in the listed payment amount.
            </li>
            <li>
                <strong>Booking details:</strong> Check your event date, guest count, package, and included dishes before submitting. Contact Madhuram Catering if you need to discuss a change; changes depend on availability and owner approval.
            </li>
        </ol>

        <a class="terms-back-link" href="ReviewOrder.aspx">Back to order review</a>
    </section>
</asp:Content>
