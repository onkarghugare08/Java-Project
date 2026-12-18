<%@page contentType="text/html" pageEncoding="UTF-8" session="false"%>
<%@page import="java.util.List, ngo.Stories"%>
<% List<Stories.Story> stories = Stories.from(application); %>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <%@include file="/WEB-INF/jspf/head.jspf" %>
    <title>Save Poor | Food and clothes for families in Gadhinglaj</title>
    <meta name="description" content="Save Poor collects spare food and clothes from homes and shops in Gadhinglaj and brings them to families who need them.">
</head>
<body>
<a class="skip-link" href="#main">Skip to content</a>
<header class="site-header">
    <div class="toran" aria-hidden="true"></div>
    <div class="wrap bar">
        <a class="brand" href="index.jsp"><img src="assets/images/logo.png" alt=""> Save Poor</a>
        <nav class="site-nav" aria-label="Main">
            <a href="index.jsp" aria-current="page">Home</a>
            <a href="about.html">About</a>
            <a href="contact.jsp">Contact</a>
            <a href="User_login.jsp">Sign in</a>
            <a class="btn btn-primary" href="User_registration.jsp">Start donating</a>
        </nav>
    </div>
</header>

<main id="main">
    <section class="hero">
        <div class="wrap">
            <div>
                <h1>Your extra meal is someone&rsquo;s dinner tonight.</h1>
                <p class="lede">Save Poor collects spare food and clothes from homes and shops in Gadhinglaj and brings them to families who need them. List what you have, pick a time, and a volunteer comes to your door.</p>
                <div class="actions">
                    <a class="btn btn-primary" href="User_registration.jsp">Start donating</a>
                    <a class="btn btn-quiet" href="#how">See how pickup works</a>
                </div>
            </div>
            <figure>
                <img src="assets/images/banner1.jpg" alt="A group of children smiling and waving at the camera" style="object-position: 46% 50%;" width="1760" height="900">
                <figcaption><strong>Pickups six days a week</strong>Monday to Saturday, 9 am to 6 pm, anywhere in Gadhinglaj.</figcaption>
            </figure>
        </div>
    </section>

    <section class="band band-haldi" id="how" aria-labelledby="how-title">
        <div class="wrap">
            <div class="section-head">
                <h2 id="how-title">How pickup works</h2>
                <p>You don&rsquo;t need to travel anywhere. Most donors finish in under five minutes.</p>
            </div>
            <ol class="steps">
                <li>
                    <h3>Create an account</h3>
                    <p>Register once with your name, address and mobile number.</p>
                </li>
                <li>
                    <h3>List what you can give</h3>
                    <p>Tell us the food or clothes, how much, and when food is good until.</p>
                </li>
                <li>
                    <h3>Book a pickup</h3>
                    <p>Choose a date and time that suits you. Keep it packed by the door.</p>
                </li>
                <li>
                    <h3>We hand it over</h3>
                    <p>Volunteers deliver it the same day to families, hostels and children&rsquo;s homes.</p>
                </li>
            </ol>
        </div>
    </section>

    <section class="band" aria-labelledby="give-title">
        <div class="wrap">
            <div class="section-head">
                <h2 id="give-title">What you can give</h2>
                <p>We collect two things, and we collect them well.</p>
            </div>
            <div class="gives">
                <article class="give">
                    <h3>Food</h3>
                    <ul>
                        <li>Freshly cooked meals left over from functions, hostels and kitchens</li>
                        <li>Packed food that is still within its date</li>
                        <li>Veg and non-veg, kept separate</li>
                    </ul>
                    <a class="btn btn-quiet btn-sm" href="food_listing.jsp">Donate food</a>
                </article>
                <article class="give">
                    <h3>Clothes</h3>
                    <ul>
                        <li>New or gently used clothes for men, women and children</li>
                        <li>Washed, folded and free of tears</li>
                        <li>Blankets and shawls before winter</li>
                    </ul>
                    <a class="btn btn-quiet btn-sm" href="clothlisting.jsp">Donate clothes</a>
                </article>
            </div>
        </div>
    </section>

<% if (!stories.isEmpty()) { %>
    <section class="band band-haldi" id="stories" aria-labelledby="stories-title">
        <div class="wrap">
            <div class="section-head">
                <h2 id="stories-title">Stories</h2>
                <p>See how a donation reaches a family. Videos play from YouTube when you press play.</p>
            </div>
            <div class="stories">
<%     for (Stories.Story story : stories) { %>
                <figure class="story">
                    <div class="story-video">
                        <button type="button" class="story-play" data-video-id="<%= story.videoId %>" data-video-title="<%= esc(story.title) %>">
                            <img src="https://i.ytimg.com/vi/<%= story.videoId %>/hqdefault.jpg" alt="" width="480" height="360" loading="lazy">
                            <span class="story-play-icon" aria-hidden="true"></span>
                            <span class="visually-hidden">Play video: <%= esc(story.title) %></span>
                        </button>
                    </div>
                    <figcaption><%= esc(story.title) %></figcaption>
                </figure>
<%     } %>
            </div>
        </div>
    </section>
<% } %>

    <section class="band band-leaf" aria-labelledby="visit-title">
        <div class="wrap">
            <div class="section-head">
                <h2 id="visit-title">Talk to us</h2>
                <p>Got a large amount from a wedding or event? Call ahead and we&rsquo;ll send more hands.</p>
            </div>
            <div class="visit">
                <div>
                    <h3>Visit</h3>
                    <address>24, Gandhi Nagar, near Big Bazaar<br>Gadhinglaj, Kolhapur</address>
                </div>
                <div>
                    <h3>Call</h3>
                    <p><a href="tel:+917218438735">+91 72184 38735</a><br>Monday to Saturday, 9 am to 6 pm</p>
                </div>
                <div>
                    <h3>Email</h3>
                    <p><a href="mailto:ngo12@gmail.com">ngo12@gmail.com</a><br><a href="mailto:Trust15@gmail.com">Trust15@gmail.com</a></p>
                </div>
            </div>
        </div>
    </section>
</main>

<footer class="site-footer">
    <div class="wrap">
        <p>&copy; 2026 Save Poor, Gadhinglaj. Designed by Onkar.</p>
        <p><a href="login.jsp">Staff sign in</a></p>
    </div>
</footer>
</body>
</html>
