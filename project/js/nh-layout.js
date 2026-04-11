(function () {
  "use strict";

  function partialBase() {
    var scripts = document.getElementsByTagName("script");
    for (var i = scripts.length - 1; i >= 0; i--) {
      var src = scripts[i].getAttribute("src");
      if (src && src.indexOf("nh-layout.js") !== -1) {
        var idx = src.indexOf("js/nh-layout.js");
        if (idx !== -1) return src.slice(0, idx);
      }
    }
    return "";
  }

  var base = partialBase();
  var headerUrl = base + "partials/header.html";
  var footerUrl = base + "partials/footer.html";
  var headers = document.querySelectorAll("[data-nh-header]");
  var footers = document.querySelectorAll("[data-nh-footer]");

  function inject(url, nodes) {
    if (!nodes.length) return Promise.resolve();
    return fetch(url, { cache: "no-store" })
      .then(function (r) {
        if (!r.ok) throw new Error(String(r.status));
        return r.text();
      })
      .then(function (html) {
        var trimmed = html.trim();
        nodes.forEach(function (el) {
          el.outerHTML = trimmed;
        });
      });
  }

  Promise.all([
    inject(headerUrl, headers),
    inject(footerUrl, footers),
  ]).catch(function () {
    headers.forEach(function (el) {
      el.innerHTML =
        '<p style="color:#444;text-align:center;padding:8px">Header load failed. Use a local web server (e.g. Live Server).</p>';
    });
    footers.forEach(function (el) {
      el.innerHTML =
        '<p style="text-align:center;padding:12px;color:#64748b">Footer load failed. Use a local web server.</p>';
    });
  });

  /* Package search — all pages; longest keyword wins */
  var ROUTES = [
    { href: "LehLadakh.html", keys: ["leh ladakh", "ladakh", "leh"] },
    { href: "UttarPradesh.html", keys: ["uttar pradesh", "uttarpradesh", "agra", "varanasi", "taj mahal", "taj"] },
    { href: "ArunachalPradesh.html", keys: ["arunachal pradesh", "arunachal", "tawang"] },
    { href: "TamilNadu.html", keys: ["tamil nadu", "tamilnadu", "chennai", "ooty", "mahabalipuram"] },
    { href: "SriLanka.html", keys: ["sri lanka", "srilanka", "colombo"] },
    { href: "Internatinol.html", keys: ["international", "internatinol"] },
    { href: "kasmir.html", keys: ["kashmir", "kasmir", "srinagar", "gulmarg"] },
    { href: "himachal.html", keys: ["himachal", "manali", "shimla", "dharamshala", "kullu"] },
    { href: "Uttarakhand.html", keys: ["uttarakhand", "rishikesh", "nainital", "haridwar", "mussoorie"] },
    { href: "Meghalaya.html", keys: ["meghalaya", "shillong", "cherrapunji"] },
    { href: "Rajasthan.html", keys: ["rajasthan", "jaipur", "jaisalmer", "udaipur", "jodhpur"] },
    { href: "Karnataka.html", keys: ["karnataka", "hampi", "coorg", "mysore", "bangalore", "bengaluru"] },
    { href: "Kerala.html", keys: ["kerala", "munnar", "alleppey", "allepey", "backwater"] },
    { href: "Andaman.html", keys: ["andaman", "nicobar", "port blair"] },
    { href: "Nepal.html", keys: ["nepal", "kathmandu", "pokhara"] },
    { href: "Vietnam.html", keys: ["vietnam", "halong", "hanoi"] },
    { href: "Maldives.html", keys: ["maldives", "male"] },
    { href: "Bali.html", keys: ["bali", "indonesia"] },
    { href: "Singapore.html", keys: ["singapore"] },
    { href: "Dubai.html", keys: ["dubai", "uae"] },
    { href: "Bhutan.html", keys: ["bhutan"] },
    { href: "Gujarat.html", keys: ["gujarat", "kutch", "rann", "somnath", "gir"] },
    { href: "Goa.html", keys: ["goa"] },
    { href: "Sikkim.html", keys: ["sikkim", "gangtok", "darjeeling"] },
    { href: "packages.html", keys: ["packages", "package", "tour package"] },
    { href: "domestic.html", keys: ["domestic"] },
  ];

  function norm(s) {
    return String(s || "")
      .toLowerCase()
      .replace(/\s+/g, " ")
      .trim();
  }

  function findPackageHref(query) {
    var s = norm(query);
    if (!s) return null;
    var compact = s.replace(/\.html$/i, "").replace(/\s+/g, "").toLowerCase();
    var i, j, r, hb, pairs, p, k, a;

    pairs = [];
    for (i = 0; i < ROUTES.length; i++) {
      r = ROUTES[i];
      hb = r.href.replace(/\.html$/i, "").toLowerCase();
      pairs.push({ k: hb, href: r.href, len: hb.length });
      for (j = 0; j < r.keys.length; j++) {
        k = r.keys[j].toLowerCase();
        pairs.push({ k: k, href: r.href, len: k.length });
      }
    }
    pairs.sort(function (a, b) {
      return b.len - a.len;
    });

    for (i = 0; i < pairs.length; i++) {
      p = pairs[i];
      if (!p.k) continue;
      if (s === p.k || compact === p.k.replace(/\s+/g, "")) return p.href;
    }
    for (i = 0; i < pairs.length; i++) {
      p = pairs[i];
      if (!p.k) continue;
      if (s.indexOf(p.k) !== -1) return p.href;
    }
    return null;
  }

  document.addEventListener(
    "submit",
    function (e) {
      var form = e.target;
      if (!form || form.id !== "nh-pkg-search-form") return;
      e.preventDefault();
      var input = form.querySelector("#nh-pkg-search-q");
      if (!input) return;
      var href = findPackageHref(input.value);
      if (href) {
        window.location.href = href;
      } else {
        window.location.href = "packages.html";
      }
    },
    true
  );
})();
