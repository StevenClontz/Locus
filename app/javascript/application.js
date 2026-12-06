// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Typeset LaTeX in elements marked .mathjax after each Turbo navigation.
document.addEventListener("turbo:load", () => {
  if (window.MathJax?.typeset) {
    MathJax.typeset(document.querySelectorAll(".mathjax"))
  }
})
