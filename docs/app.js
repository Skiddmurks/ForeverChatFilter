(function () {
  "use strict";

  var cfg = window.SITE_CONFIG || {};

  // Hydrate text and links from site-config.js
  function hydrateConfig() {
    var textMap = {
      addonName: cfg.addonName || "ForeverChatFilter",
      version: cfg.version ? "v" + cfg.version : "v1.0.0",
      interfaceVersion: cfg.interfaceVersion || "16001",
      authorName: cfg.authorName || "Skiddmurks",
    };

    var linkMap = {
      githubUrl: cfg.githubUrl,
      curseforgeUrl: cfg.curseforgeUrl,
      buyMeACoffeeUrl: cfg.buyMeACoffeeUrl,
      issuesUrl: cfg.issuesUrl,
    };

    document.querySelectorAll("[data-config-text]").forEach(function (el) {
      var key = el.getAttribute("data-config-text");
      if (textMap[key]) {
        el.textContent = textMap[key];
      }
    });

    document.querySelectorAll("[data-config-href]").forEach(function (el) {
      var key = el.getAttribute("data-config-href");
      if (linkMap[key]) {
        el.setAttribute("href", linkMap[key]);
      }
    });
  }

  // Interactive simulator mirroring ForeverChatFilter's Lua logic
  var PRESETS = {
    boosts: ["wts boost", "selling boost", "carry run", "mara boost", "wts + stockades"],
    rmt: ["cheap gold", "buy gold", "www.", ".com", "discord.gg/"],
    guild: ["is recruiting", "recruiting all", "semi-hardcore", "raid times"],
  };

  var WATCH_RULES = ["lfm + brd", "ony buff", "wcb"];
  var WHITELIST = ["barrow deeps"];

  var state = {
    boosts: true,
    rmt: true,
    guild: true,
    watch: true,
  };

  var LEET_MAP = {
    "0": "o",
    "1": "i",
    "3": "e",
    "4": "a",
    "5": "s",
    "7": "t",
    "@": "a",
    "$": "s",
    "!": "i",
  };

  function cleanMessage(raw) {
    return (raw || "")
      .replace(/\|c[0-9a-fA-F]{8}/g, "")
      .replace(/\|r/g, "")
      .replace(/\|H[^|]*\|h([^|]*)\|h/g, "$1")
      .replace(/\|T[^|]*\|t/g, "")
      .replace(/\s+/g, " ")
      .trim()
      .toLowerCase();
  }

  function normalizeObfuscation(text) {
    return text
      .replace(/[013457@$!]/g, function (ch) {
        return LEET_MAP[ch] || ch;
      })
      .replace(/[._\-*'~]+/g, "")
      .replace(/([a-z])\1+/g, "$1")
      .replace(/\s+/g, " ");
  }

  function termMatches(term, clean, deobf) {
    if (clean.indexOf(term) !== -1) {
      return true;
    }
    if (term.length >= 4) {
      var normTerm = normalizeObfuscation(term);
      if (normTerm && deobf.indexOf(normTerm) !== -1) {
        return true;
      }
    }
    return false;
  }

  function ruleMatches(rule, clean, deobf) {
    var tokenized = rule.toLowerCase().replace(/\s+-\s+/g, "\0-");
    var chunks = tokenized.split("\0-");
    var includes = (chunks[0] || "").split("+").map(function (p) {
      return p.trim();
    }).filter(Boolean);
    var excludes = chunks.slice(1).map(function (p) {
      return p.trim();
    }).filter(Boolean);
    if (!includes.length) {
      return false;
    }
    var incOk = includes.every(function (term) {
      return termMatches(term, clean, deobf);
    });
    if (!incOk) {
      return false;
    }
    var excHit = excludes.some(function (term) {
      return termMatches(term, clean, deobf);
    });
    return !excHit;
  }

  function evaluateMessage(raw) {
    var clean = cleanMessage(raw);
    if (!clean) {
      return { status: "empty", reason: "Type or pick a sample message above." };
    }
    var deobf = normalizeObfuscation(clean);

    for (var w = 0; w < WHITELIST.length; w++) {
      if (clean.indexOf(WHITELIST[w]) !== -1) {
        if (state.watch) {
          for (var ww = 0; ww < WATCH_RULES.length; ww++) {
            if (ruleMatches(WATCH_RULES[ww], clean, deobf)) {
              return { status: "watch", reason: "Whitelisted (" + WHITELIST[w] + ") + Watch: " + WATCH_RULES[ww] };
            }
          }
        }
        return { status: "allowed", reason: "Whitelisted: " + WHITELIST[w] };
      }
    }

    var activeGroups = ["boosts", "rmt", "guild"];
    for (var g = 0; g < activeGroups.length; g++) {
      var key = activeGroups[g];
      if (!state[key]) {
        continue;
      }
      var list = PRESETS[key];
      for (var i = 0; i < list.length; i++) {
        if (ruleMatches(list[i], clean, deobf)) {
          var isPlainMatch = list[i].split("+").every(function (p) {
            return clean.indexOf(p.trim()) !== -1;
          });
          var suffix = isPlainMatch ? "" : " (anti-obfuscation)";
          return { status: "blocked", reason: "Matched " + key + " rule: \"" + list[i] + "\"" + suffix };
        }
      }
    }

    if (state.watch) {
      for (var j = 0; j < WATCH_RULES.length; j++) {
        if (ruleMatches(WATCH_RULES[j], clean, deobf)) {
          return { status: "watch", reason: "Matched Watchlist rule: \"" + WATCH_RULES[j] + "\"" };
        }
      }
    }

    return { status: "allowed", reason: "No blocked keywords matched — shown normally in chat." };
  }

  function initSimulator() {
    var input = document.getElementById("sim-input");
    var resultEl = document.getElementById("sim-result");
    var testBtn = document.getElementById("sim-test-btn");
    if (!input || !resultEl) {
      return;
    }

    function render() {
      var res = evaluateMessage(input.value);
      resultEl.innerHTML = "";

      var badge = document.createElement("span");
      badge.className = "result-badge " + (res.status === "blocked" ? "blocked" : res.status === "watch" ? "watch" : "allowed");
      badge.textContent = res.status === "blocked"
        ? "BLOCKED"
        : res.status === "watch"
          ? "ALLOWED + WATCH ALERT"
          : res.status === "empty"
            ? "READY"
            : "ALLOWED";

      var text = document.createElement("span");
      text.textContent = res.reason;

      resultEl.appendChild(badge);
      resultEl.appendChild(text);
    }

    document.querySelectorAll("[data-preset-toggle]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        var key = btn.getAttribute("data-preset-toggle");
        state[key] = !state[key];
        btn.classList.toggle("active", state[key]);
        render();
      });
    });

    document.querySelectorAll("[data-sample-msg]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        input.value = btn.getAttribute("data-sample-msg") || "";
        render();
      });
    });

    input.addEventListener("input", render);
    if (testBtn) {
      testBtn.addEventListener("click", render);
    }

    render();
  }

  function initCopyPath() {
    var btn = document.getElementById("copy-path-btn");
    var code = document.getElementById("install-path");
    if (!btn || !code) {
      return;
    }

    btn.addEventListener("click", function () {
      var value = code.textContent || "";
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(value).then(function () {
          showCopied(btn);
        }).catch(function () {
          fallbackCopy(value, btn);
        });
      } else {
        fallbackCopy(value, btn);
      }
    });
  }

  function fallbackCopy(value, btn) {
    var ta = document.createElement("textarea");
    ta.value = value;
    ta.style.position = "fixed";
    ta.style.opacity = "0";
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand("copy");
      showCopied(btn);
    } finally {
      document.body.removeChild(ta);
    }
  }

  function showCopied(btn) {
    var orig = btn.textContent;
    btn.textContent = "Copied!";
    setTimeout(function () {
      btn.textContent = orig;
    }, 1600);
  }

  hydrateConfig();
  initSimulator();
  initCopyPath();
})();
