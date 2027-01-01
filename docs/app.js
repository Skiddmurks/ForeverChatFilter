(function () {
  "use strict";

  var cfg = window.SITE_CONFIG || {};

  // Hydrate text and links from site-config.js
  function hydrateConfig() {
    var textMap = {
      addonName: cfg.addonName || "ForeverChatFilter",
      version: cfg.version ? "v" + cfg.version : null,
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
      .replace(/\|cn[^:]+:/g, "")
      .replace(/\|c[0-9a-fA-F]{8}/g, "")
      .replace(/\|r/g, "")
      .replace(/\|H[\s\S]*?\|h([\s\S]*?)\|h/g, "$1")
      .replace(/\|T[\s\S]*?\|t/g, "")
      .replace(/\|A:[\s\S]*?\|a/g, "")
      .replace(/\|K[\s\S]*?\|k/g, "")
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
    if (/^[._\-*'~]|[._\-*'~]$/.test(term)) {
      return false;
    }
    var normTerm = normalizeObfuscation(term).trim();
    var alnumOnly = normTerm.replace(/[^a-z0-9]/g, "");
    if (alnumOnly.length >= 4 && deobf.indexOf(normTerm) !== -1) {
      return true;
    }
    return false;
  }

  function parseRule(rule) {
    var norm = (rule || "").toLowerCase().replace(/\s+/g, " ").trim();
    if (!norm) {
      return { includes: [], excludes: [] };
    }
    var chunks = norm.split(" - ");
    var includes = (chunks[0] || "").split(" + ").map(function (p) {
      return p.trim();
    }).filter(Boolean);
    var excludes = chunks.slice(1).map(function (p) {
      return p.trim();
    }).filter(Boolean);
    return { includes: includes, excludes: excludes };
  }

  function ruleMatches(rule, clean, deobf) {
    var parsed = typeof rule === "string" ? parseRule(rule) : rule;
    if (!parsed.includes.length) {
      return false;
    }
    var incOk = parsed.includes.every(function (term) {
      return termMatches(term, clean, deobf);
    });
    if (!incOk) {
      return false;
    }
    var excHit = parsed.excludes.some(function (term) {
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
        var parsed = parseRule(list[i]);
        if (ruleMatches(parsed, clean, deobf)) {
          var isPlainMatch = parsed.includes.every(function (term) {
            return clean.indexOf(term) !== -1;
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
      var key = btn.getAttribute("data-preset-toggle");
      btn.setAttribute("aria-pressed", String(Boolean(state[key])));
      btn.addEventListener("click", function () {
        state[key] = !state[key];
        btn.classList.toggle("active", state[key]);
        btn.setAttribute("aria-pressed", String(state[key]));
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
    if (!btn.dataset.origLabel) {
      btn.dataset.origLabel = btn.textContent || "Copy";
    }
    if (btn._copyTimer) {
      clearTimeout(btn._copyTimer);
    }
    btn.textContent = "Copied!";
    btn._copyTimer = setTimeout(function () {
      btn.textContent = btn.dataset.origLabel;
      btn._copyTimer = null;
    }, 1600);
  }

  hydrateConfig();
  initSimulator();
  initCopyPath();
})();
