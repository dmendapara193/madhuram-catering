
<%@ Page Title="Home"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="Home.aspx.cs"
    Inherits="MadhuramCatering.Customer.Home" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <section class="hero">

        <div class="hero-content">
            <h1>
                Delicious Food.
                <span>Perfect Events.</span>
            </h1>

            <p>
                Make your special occasions memorable
                with delicious food and professional
                catering services.
            </p>

            <div class="hero-buttons">
                <a href="Packages.aspx" class="btn-orange">
                    Browse Packages
                </a>

                <a href="CreateMenu.aspx" class="btn-light">
                    Create Your Menu
                </a>
            </div>
        </div>

        <div class="hero-image">
            <img src="../Images/c1.jpg"
                alt="Delicious Catering Food" />
        </div>

    </section>

    <section class="stats">

        <div class="stat-item">
            <div class="stat-icon">🏆</div>
            <h3>10+</h3>
            <p>Years Experience</p>
        </div>

        <div class="stat-item">
            <div class="stat-icon">♨</div>
            <h3>500+</h3>
            <p>Happy Customers</p>
        </div>          

        <div class="stat-item">
            <div class="stat-icon">▦</div>
            <h3>600+</h3>
            <p>Events Served</p>
        </div>

        <div class="stat-item">
            <div class="stat-icon">☕</div>
            <h3>50+</h3>
            <p>Food Varieties</p>
        </div>

    </section>

    <section class="why-section">

        <div class="section-title">
            <span></span>
            <h2>WHY CHOOSE US</h2>
            <span></span>
        </div>

        <div class="why-cards">

            <div class="why-card">
                <div class="why-icon">♧</div>
                <h3>Fresh & Quality Food</h3>
                <p>
                    We use fresh ingredients to deliver
                    delicious food for every event.
                </p>
            </div>

            <div class="why-card">
                <div class="why-icon">★</div>
                <h3>Customizable Menu</h3>
                <p>
                    Create your own menu with
                    your favorite dishes.
                </p>
            </div>

            <div class="why-card">
                <div class="why-icon">♙</div>
                <h3>Professional Service</h3>
                <p>
                    Our experienced team ensures
                    a smooth and memorable event.
                </p>
            </div>

            <div class="why-card">
                <div class="why-icon">♧</div>
                <h3>On-Time Delivery</h3>
                <p>
                    We ensure your food and services
                    arrive on time.
                </p>
            </div>

        </div>

    </section>

    <section class="event-section">

        <div class="event-card">

            <div class="event-item">
                <img src="../Images/c2.jpg"
                    alt="Wedding" />
                <h3>Wedding</h3>
                <p>
                    Making your big day
                    more special.
                </p>
            </div>

            <div class="event-item">
                <img src="../Images/c3.jpg"
                    alt="Birthday" />
                <h3>Birthday</h3>
                <p>
                    Delicious food for your
                    special celebration.
                </p>
            </div>

            <div class="event-item">
                <img src="../Images/c4.jpg"
                    alt="Corporate Event" />
                <h3>Corporate</h3>
                <p>
                    Professional catering for
                    meetings and events.
                </p>
            </div>

            <div class="event-item">
                <img src="../Images/c5.jpg"
                    alt="Tour and Group" />
                <h3>Tour / Group</h3>
                <p>
                    Perfect food for your
                    group travel plans.
                </p>
            </div>

        </div>

    </section>

    <section class="cta-section">

        <h2>READY TO PLAN YOUR EVENT?</h2>

        <p>
            Let's make your celebration unforgettable
            with our delicious food and services.
        </p>

        <div class="cta-buttons">
            <a href="Packages.aspx" class="cta-outline">
                Explore Packages
            </a>

            <a href="CreateMenu.aspx" class="cta-white">
                Create Your Menu
            </a>
        </div>

    </section>

</asp:Content>