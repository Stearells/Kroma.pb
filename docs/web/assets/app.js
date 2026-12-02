/* Kroma documentation - small progressive-enhancement layer. */
(function () {
  "use strict";

  function ready(fn) {
    if (document.readyState !== "loading") fn();
    else document.addEventListener("DOMContentLoaded", fn);
  }

  ready(function () {
    /* Mobile navigation ---------------------------------------------------- */
    var menuButton = document.querySelector(".menu-btn");
    var nav = document.querySelector(".nav");
    if (menuButton && nav) {
      menuButton.addEventListener("click", function () {
        var open = nav.classList.toggle("open");
        menuButton.setAttribute("aria-expanded", open ? "true" : "false");
      });
    }

    /* Active table-of-contents entry -------------------------------------- */
    var tocLinks = Array.prototype.slice.call(document.querySelectorAll(".toc a[href^='#']"));
    if (tocLinks.length) {
      var sections = tocLinks.map(function (link) {
        return document.getElementById(link.getAttribute("href").slice(1));
      }).filter(Boolean);

      function markActive() {
        var scrollY = window.scrollY || window.pageYOffset;
        var current = sections[0];
        sections.forEach(function (section) {
          if (section.offsetTop - 120 <= scrollY) current = section;
        });
        tocLinks.forEach(function (link) {
          link.classList.toggle("on", current && link.getAttribute("href") === "#" + current.id);
        });
      }
      window.addEventListener("scroll", markActive, { passive: true });
      markActive();
    }

    /* Copy buttons for code blocks --------------------------------------- */
    var isRussian = document.documentElement.lang === "ru";
    var copyLabel = isRussian ? "копировать" : "copy";
    var copiedLabel = isRussian ? "скопировано" : "copied";
    Array.prototype.forEach.call(document.querySelectorAll("pre"), function (pre) {
      if (pre.querySelector("button")) return;
      var button = document.createElement("button");
      button.className = "copy-btn";
      button.type = "button";
      button.textContent = copyLabel;
      button.addEventListener("click", function () {
        var text = pre.querySelector("code") ? pre.querySelector("code").innerText : pre.innerText;
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(text).then(function () {
            button.textContent = copiedLabel;
            window.setTimeout(function () { button.textContent = copyLabel; }, 1400);
          });
        }
      });
      pre.appendChild(button);
    });

    /* Generated API index -------------------------------------------------- */
    var root = document.getElementById("api-root");
    if (!root || !window.KROMA_API) return;

    var api = window.KROMA_API;
    var search = document.getElementById("api-search");
    var total = document.getElementById("api-total");
    var empty = document.getElementById("api-empty");
    var constantsRoot = document.getElementById("api-constants");

    function esc(value) {
      return String(value)
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;");
    }

    function renderSignature(item) {
      var signature = esc(item.signature);
      var escapedName = esc(item.name);
      signature = signature.replace(escapedName, '<span class="name">' + escapedName + "</span>");
      var ret = item.returns ? '<span class="ty"> -&gt; ' + esc(item.returns) + "</span>" : "";
      return '<div class="sig">' + signature + ret + "</div>";
    }

    var functionCount = 0;
    api.categories.forEach(function (category) {
      var section = document.createElement("section");
      section.className = "api-section";
      section.setAttribute("data-category", category.name);

      var heading = document.createElement("h3");
      heading.innerHTML = esc(category.name) +
        ' <span class="api-count">' + category.items.length + "</span>";
      section.appendChild(heading);

      category.items.forEach(function (item) {
        var row = document.createElement("div");
        row.className = "api-item";
        row.setAttribute("data-search", (item.name + " " + item.signature + " " + category.name).toLowerCase());
        row.innerHTML = renderSignature(item);
        section.appendChild(row);
        functionCount++;
      });

      root.appendChild(section);
    });

    if (constantsRoot) {
      var group = document.createElement("div");
      group.className = "api-const-grid";
      api.constants.forEach(function (constant) {
        var chip = document.createElement("span");
        chip.className = "chip api-const";
        chip.setAttribute("data-search", (constant.name + " " + constant.value).toLowerCase());
        chip.textContent = constant.name + (constant.value ? " = " + constant.value : "");
        group.appendChild(chip);
      });
      constantsRoot.appendChild(group);
    }

    if (total) {
      total.textContent = String(functionCount);
    }

    function applyFilter() {
      var query = search ? search.value.trim().toLowerCase() : "";
      var visible = 0;
      Array.prototype.forEach.call(root.querySelectorAll(".api-section"), function (section) {
        var shown = 0;
        Array.prototype.forEach.call(section.querySelectorAll(".api-item"), function (item) {
          var matches = !query || item.getAttribute("data-search").indexOf(query) !== -1;
          item.classList.toggle("hidden", !matches);
          if (matches) shown++;
        });
        section.classList.toggle("hidden", shown === 0);
        visible += shown;
      });

      if (constantsRoot) {
        var constants = constantsRoot.querySelectorAll(".api-const");
        Array.prototype.forEach.call(constants, function (chip) {
          var matches = !query || chip.getAttribute("data-search").indexOf(query) !== -1;
          chip.classList.toggle("hidden", !matches);
        });
        constantsRoot.classList.toggle("hidden", query !== "" && visible === 0 &&
          Array.prototype.filter.call(constants, function (chip) {
            return !chip.classList.contains("hidden");
          }).length === 0);
      }

      if (empty) empty.classList.toggle("hidden", visible !== 0 || query === "");
      if (total) total.textContent = String(visible);
    }

    if (search) {
      search.addEventListener("input", applyFilter);
      search.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
          search.value = "";
          applyFilter();
        }
      });
    }
    applyFilter();
  });
})();
