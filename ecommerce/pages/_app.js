// pages/_app.js

// Store styles, split by area. Order is the cascade: later files win, so keep 10-phone last.
import "../styles/global/01-base-navbar.css";
import "../styles/global/02-hero-categories.css";
import "../styles/global/03-products-cart.css";
import "../styles/global/04-product-page.css";
import "../styles/global/05-footer.css";
import "../styles/global/06-auth.css";
import "../styles/global/07-home-layout.css";
import "../styles/global/08-theme-background.css";
import "../styles/global/09-design-tokens.css";
import "../styles/global/10-phone.css";
import "../styles/admin.css";
import { Layout } from "../components";
import { StateContext } from "../context/StateContext";
import { Toaster } from "react-hot-toast";
export default function App({ Component, pageProps }) {
  return (
    <StateContext>
      <Layout>
        <Toaster />
        <Component {...pageProps} />
      </Layout>
    </StateContext>
  );
}
