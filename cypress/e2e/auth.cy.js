// Feature 5.5: sign-up and login, both the happy path and the unhappy paths.
describe("Sign up and sign in", () => {
  const password = "correct-horse-battery";

  // Every run uses a fresh email address so the tests can be repeated.
  const unique = () => `${Date.now()}${Math.floor(Math.random() * 1000)}`;

  function fillSignUp({ username, email, pw = password }) {
    cy.get("#user_username").clear().type(username);
    cy.get("#user_email").clear().type(email);
    cy.get("#user_password").clear().type(pw);
    cy.get("#user_password_confirmation").clear().type(pw);
  }

  it("lets a new customer sign up and sign out (happy path)", () => {
    const id = unique();
    cy.visit("/users/sign_up");
    fillSignUp({ username: `shopper${id}`, email: `shopper${id}@example.com` });
    cy.contains("input[type=submit]", "Sign up").click();

    cy.contains("Welcome! You have signed up successfully.");
    cy.contains("My orders");

    cy.contains("button", "Sign out").click();
    cy.contains("Signed out successfully.");
    cy.contains("Sign in");
  });

  it("lets an existing customer sign in (happy path)", () => {
    const id = unique();
    const email = `returning${id}@example.com`;

    cy.visit("/users/sign_up");
    fillSignUp({ username: `returning${id}`, email });
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Welcome! You have signed up successfully.");
    cy.contains("button", "Sign out").click();
    cy.contains("Signed out successfully.");

    cy.visit("/users/sign_in");
    cy.get("#user_email").type(email);
    cy.get("#user_password").type(password);
    cy.contains("input[type=submit]", "Sign in").click();
    cy.contains("Signed in successfully.");
  });

  it("refuses a sign up with a taken email address (unhappy path)", () => {
    const id = unique();
    const email = `taken${id}@example.com`;

    cy.visit("/users/sign_up");
    fillSignUp({ username: `first${id}`, email });
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Welcome! You have signed up successfully.");
    cy.contains("button", "Sign out").click();
    cy.contains("Signed out successfully.");

    cy.visit("/users/sign_up");
    fillSignUp({ username: `second${id}`, email });
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Email has already been taken");
  });

  it("refuses a sign up with a short password (unhappy path)", () => {
    const id = unique();
    cy.visit("/users/sign_up");
    fillSignUp({ username: `short${id}`, email: `short${id}@example.com`, pw: "abc" });
    cy.contains("input[type=submit]", "Sign up").click();
    cy.contains("Password is too short");
  });

  it("refuses the wrong password (unhappy path)", () => {
    cy.visit("/users/sign_in");
    cy.get("#user_email").type("nobody@example.com");
    cy.get("#user_password").type("wrong-password");
    cy.contains("input[type=submit]", "Sign in").click();
    cy.contains(/invalid email or password/i);
  });

  it("sends a signed-out visitor to sign in when they try to check out (unhappy path)", () => {
    cy.visit("/checkout/new");
    cy.url().should("include", "/users/sign_in");
  });
});