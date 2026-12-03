// Feature 5.5: fill the cart, change it, then check out as far as the invoice.
// (The payment itself happens on Stripe's own site, so the test stops at the invoice.)
describe("Shopping cart and checkout", () => {
  const password = "correct-horse-battery";

  function addFirstProductToCart() {
    cy.visit("/");
    cy.get(".product-card").first().within(() => {
      cy.contains("button", "Add to cart").click();
    });
    cy.contains("was added to your cart");
  }

  it("shows products, a search box and pagination on the front page", () => {
    cy.visit("/");
    cy.get(".product-card").should("have.length.greaterThan", 5);
    cy.get(".pagination").should("exist");
    cy.get("input[type=search]").should("exist");
  });

  it("searches by keyword within a category", () => {
    cy.visit("/");
    cy.get("input[type=search]").first().type("jerky");
    cy.get("select[name=category_id]").first().select("Jerky & Meat Sticks");
    cy.contains("input[type=submit]", "Search").first().click();
    cy.contains("Search results");
    cy.get(".product-card").should("have.length.greaterThan", 0);
  });

  it("adds a product, changes its quantity and removes it (happy path)", () => {
    addFirstProductToCart();

    cy.visit("/cart");
    cy.get("tbody tr").should("have.length", 1);

    // Edit the quantity on its own...
    cy.get("tbody input[name=quantity]").clear().type("3");
    cy.contains("tbody input[type=submit]", "Update").click();
    cy.contains("Quantity updated.");
    cy.get("tbody input[name=quantity]").should("have.value", "3");

    // ...then remove the item with its own button.
    cy.contains("tbody button", "Remove").click();
    cy.contains("Your cart is empty.");
  });

  it("will not accept a quantity below one (unhappy path)", () => {
    addFirstProductToCart();
    cy.visit("/cart");

    // The browser blocks 0 or negative numbers before the form is sent...
    cy.get("tbody input[name=quantity]").should("have.attr", "min", "1");

    // ...and the server also refuses to go below one if the form is bypassed.
    cy.get("tbody input[name=quantity]").then(($input) => {
      const form = $input[0].form;
      $input[0].removeAttribute("min");
      $input[0].value = "-5";
      form.requestSubmit();
    });
    cy.contains("Quantity updated.");
    cy.get("tbody input[name=quantity]").should("have.value", "1");
  });

  it("checks out and shows an invoice with taxes (happy path)", () => {
    const id = `${Date.now()}${Math.floor(Math.random() * 1000)}`;

    cy.visit("/users/sign_up");
    cy.get("#user_username").type(`buyer${id}`);
    cy.get("#user_email").type(`buyer${id}@example.com`);
    cy.get("#user_password").type(password);
    cy.get("#user_password_confirmation").type(password);
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Welcome! You have signed up successfully.");

    addFirstProductToCart();
    cy.visit("/cart");
    cy.contains("a", "Checkout").click();

    cy.get("#order_shipping_address").type("100 Example Street");
    cy.get("#order_shipping_city").type("Winnipeg");
    cy.get("#order_shipping_postal_code").type("R3C 0A1");
    cy.get("#order_province_id").select("Manitoba");
    cy.contains("input[type=submit]", "Review invoice").click();

    cy.contains("Invoice");
    cy.contains("GST (5%)");
    cy.contains("PST (7%)");
    cy.contains("Pending");
    cy.contains("button", "with card");

    // The order now appears in the customer's order history.
    cy.visit("/orders");
    cy.contains("Order #");
  });

  it("rejects a checkout with a bad postal code (unhappy path)", () => {
    const id = `${Date.now()}${Math.floor(Math.random() * 1000)}`;

    cy.visit("/users/sign_up");
    cy.get("#user_username").type(`badpostal${id}`);
    cy.get("#user_email").type(`badpostal${id}@example.com`);
    cy.get("#user_password").type(password);
    cy.get("#user_password_confirmation").type(password);
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Welcome! You have signed up successfully.");

    addFirstProductToCart();
    cy.visit("/checkout/new");

    cy.get("#order_shipping_address").type("100 Example Street");
    cy.get("#order_shipping_city").type("Winnipeg");
    cy.get("#order_shipping_postal_code").type("12345");
    cy.get("#order_province_id").select("Manitoba");
    cy.contains("input[type=submit]", "Review invoice").click();

    cy.contains("Shipping postal code must look like R3C 0A1");
  });
});