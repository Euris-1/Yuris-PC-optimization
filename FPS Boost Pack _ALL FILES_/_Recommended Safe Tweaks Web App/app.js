const canvas = document.getElementById("performanceCanvas");
const ctx = canvas.getContext("2d");
const fpsCap = document.getElementById("fpsCap");
const fpsValue = document.getElementById("fpsValue");
const latencyValue = document.getElementById("latencyValue");
const stabilityValue = document.getElementById("stabilityValue");
const riskValue = document.getElementById("riskValue");
const dialProgress = document.getElementById("dialProgress");
const tweakGrid = document.getElementById("tweakGrid");
const copyConfig = document.getElementById("copyConfig");
const configSnippet = document.getElementById("configSnippet");
const toast = document.getElementById("toast");
const actionButtons = document.querySelectorAll(".action-button");
const viewButtons = document.querySelectorAll("[data-view]");
const viewPanels = document.querySelectorAll("[data-view-panel]");
const query = new URLSearchParams(window.location.search);
const controlToken = query.get("token");
const canRunActions = window.location.protocol.startsWith("http") && controlToken;
const root = document.documentElement;

const modes = {
  balanced: {
    enabled: ["Game DVR Off", "Low Latency", "Stable Frame Cap", "No Mouse Accel", "Danger Scan"],
    stability: 78,
    risk: "Low"
  },
  competitive: {
    enabled: ["Game DVR Off", "Low Latency", "Stable Frame Cap", "No Mouse Accel", "High Performance Power", "Fortnite High Priority", "Network Low Latency", "Danger Scan"],
    stability: 88,
    risk: "Low"
  },
  maximum: {
    enabled: ["Game DVR Off", "Low Latency", "Stable Frame Cap", "No Mouse Accel", "High Performance Power", "Fortnite High Priority", "Network Low Latency", "Danger Scan", "Transparency Off", "Accessibility Hotkeys Off"],
    stability: 94,
    risk: "Low"
  }
};

const tweaks = [
  {
    title: "Game DVR Off",
    icon: "REC",
    description: "Stops Windows capture hooks from competing with Fortnite.",
    impact: ["FPS consistency", "Less background load"]
  },
  {
    title: "Low Latency",
    icon: "MS",
    description: "Keeps Fortnite low input latency enabled in the optimized profile.",
    impact: ["Aim feel", "Input response"]
  },
  {
    title: "Stable Frame Cap",
    icon: "FPS",
    description: "Targets 860 FPS for a 500 Hz monitor with room up to 900 FPS.",
    impact: ["860 FPS target", "Frame pacing"]
  },
  {
    title: "No Mouse Accel",
    icon: "IN",
    description: "Disables Windows and Fortnite mouse acceleration for consistency.",
    impact: ["Aim consistency", "Controller-safe"]
  },
  {
    title: "High Performance Power",
    icon: "PWR",
    description: "Uses the compatible Windows high performance power profile.",
    impact: ["CPU clocks", "Responsiveness"]
  },
  {
    title: "Fortnite High Priority",
    icon: "CPU",
    description: "Raises Fortnite CPU priority without global scheduler hacks.",
    impact: ["CPU focus", "Less hitching"]
  },
  {
    title: "Network Low Latency",
    icon: "NET",
    description: "Optional wired Ethernet profile for NIC power saving, RSS, batching, and conservative TCP values.",
    impact: ["Ping feel", "Discord safe"]
  },
  {
    title: "Previous Tweak Scan",
    icon: "SCAN",
    description: "Classifies old tweaks as safe overlap, questionable, dangerous, or cheat/ban-risk before cleanup.",
    impact: ["Inventory", "Trust"]
  },
  {
    title: "AI Process Guard",
    icon: "AI",
    description: "Continuously closes non-essential apps that respawn mid-session.",
    impact: ["Cleaner session", "Discord protected"]
  },
  {
    title: "Controller Stack Protected",
    icon: "PAD",
    description: "Keeps HID, GameInput, Bluetooth, Xbox, audio, and network services safe.",
    impact: ["Controller safe", "No input breakage"]
  },
  {
    title: "Risky Tweaks Blocked",
    icon: "SAFE",
    description: "Avoids UAC disable, BCD timer edits, memory myths, and random service killing.",
    impact: ["Stability", "Security"]
  }
];

let selectedMode = "maximum";
let particles = [];
let toastTimer = 0;
let mouse = {
  x: window.innerWidth * 0.5,
  y: window.innerHeight * 0.5,
  tx: window.innerWidth * 0.5,
  ty: window.innerHeight * 0.5
};
let displayed = {
  fps: 860,
  latency: 2.1,
  stability: 94
};

function showToast(message) {
  toast.textContent = message;
  toast.classList.add("show");
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => toast.classList.remove("show"), 2600);
}

function setView(name) {
  viewPanels.forEach((panel) => {
    panel.classList.toggle("active", panel.dataset.viewPanel === name);
  });

  viewButtons.forEach((button) => {
    button.classList.toggle("active", button.dataset.view === name);
  });
}

viewButtons.forEach((button) => {
  button.addEventListener("click", () => setView(button.dataset.view));
});

function resizeCanvas() {
  const dpr = window.devicePixelRatio || 1;
  canvas.width = Math.floor(window.innerWidth * dpr);
  canvas.height = Math.floor(window.innerHeight * dpr);
  canvas.style.width = `${window.innerWidth}px`;
  canvas.style.height = `${window.innerHeight}px`;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

  particles = Array.from({ length: Math.min(110, Math.floor(window.innerWidth / 14)) }, () => ({
    x: Math.random() * window.innerWidth,
    y: Math.random() * window.innerHeight,
    vx: (Math.random() - 0.5) * 0.45,
    vy: (Math.random() - 0.5) * 0.45,
    size: 1 + Math.random() * 2.5
  }));
}

function drawCanvas() {
  mouse.x += (mouse.tx - mouse.x) * 0.08;
  mouse.y += (mouse.ty - mouse.y) * 0.08;
  root.style.setProperty("--mouse-x", `${mouse.x}px`);
  root.style.setProperty("--mouse-y", `${mouse.y}px`);
  root.style.setProperty("--parallax-x", `${(mouse.x - window.innerWidth / 2) / 36}px`);
  root.style.setProperty("--parallax-y", `${(mouse.y - window.innerHeight / 2) / 36}px`);

  ctx.clearRect(0, 0, window.innerWidth, window.innerHeight);
  const fps = Number(fpsCap.value);
  const speed = 0.55 + fps / 900;

  particles.forEach((point, index) => {
    point.x += point.vx * speed;
    point.y += point.vy * speed;

    const mx = point.x - mouse.x;
    const my = point.y - mouse.y;
    const md = Math.hypot(mx, my);
    if (md < 190) {
      const pull = (1 - md / 190) * 0.38;
      point.x += (mx / Math.max(md, 1)) * pull;
      point.y += (my / Math.max(md, 1)) * pull;
    }

    if (point.x < -20) point.x = window.innerWidth + 20;
    if (point.x > window.innerWidth + 20) point.x = -20;
    if (point.y < -20) point.y = window.innerHeight + 20;
    if (point.y > window.innerHeight + 20) point.y = -20;

    for (let j = index + 1; j < particles.length; j += 1) {
      const other = particles[j];
      const dx = point.x - other.x;
      const dy = point.y - other.y;
      const distance = Math.hypot(dx, dy);
      if (distance < 115) {
        const alpha = (1 - distance / 115) * 0.16;
        ctx.strokeStyle = `rgba(255, 178, 62, ${alpha})`;
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(point.x, point.y);
        ctx.lineTo(other.x, other.y);
        ctx.stroke();
      }
    }

    ctx.fillStyle = index % 4 === 0 ? "rgba(97, 255, 219, 0.64)" : "rgba(255, 178, 62, 0.62)";
    ctx.beginPath();
    ctx.arc(point.x, point.y, point.size, 0, Math.PI * 2);
    ctx.fill();
  });

  drawSignalWave();
  requestAnimationFrame(drawCanvas);
}

function animateNumber(from, to, duration, render) {
  const start = performance.now();

  function frame(now) {
    const progress = Math.min(1, (now - start) / duration);
    const eased = 1 - Math.pow(1 - progress, 3);
    render(from + (to - from) * eased);
    if (progress < 1) requestAnimationFrame(frame);
  }

  requestAnimationFrame(frame);
}

function attachTilt() {
  document.querySelectorAll("[data-tilt], .tweak-card").forEach((card) => {
    if (card.dataset.tiltReady) return;
    card.dataset.tiltReady = "true";

    card.addEventListener("pointermove", (event) => {
      const rect = card.getBoundingClientRect();
      const x = (event.clientX - rect.left) / rect.width - 0.5;
      const y = (event.clientY - rect.top) / rect.height - 0.5;
      card.style.transform = `perspective(900px) rotateX(${(-y * 5).toFixed(2)}deg) rotateY(${(x * 7).toFixed(2)}deg) translateY(-3px)`;
      card.style.borderColor = "rgba(247, 208, 106, 0.38)";
    });

    card.addEventListener("pointerleave", () => {
      card.style.transform = "";
      card.style.borderColor = "";
    });
  });
}

function setupRevealCards() {
  const cards = document.querySelectorAll(".reveal-card, .command-card, .tweak-card, .timeline div, .config-summary div, .code-panel");
  if (!("IntersectionObserver" in window)) {
    cards.forEach((card) => card.classList.add("is-visible"));
    return;
  }

  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("is-visible");
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.16 });

  cards.forEach((card, index) => {
    card.classList.add("reveal-card");
    card.style.transitionDelay = `${Math.min(index * 35, 280)}ms`;
    observer.observe(card);
  });
}

function drawSignalWave() {
  const yBase = window.innerHeight * 0.76;
  const time = performance.now() / 540;
  const stability = modes[selectedMode].stability / 100;

  ctx.strokeStyle = "rgba(128, 216, 255, 0.28)";
  ctx.lineWidth = 2;
  ctx.beginPath();
  for (let x = 0; x <= window.innerWidth; x += 12) {
    const y = yBase
      + Math.sin(x / 62 + time) * (32 - stability * 20)
      + Math.sin(x / 21 - time * 1.8) * (9 - stability * 5);
    if (x === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  }
  ctx.stroke();
}

function renderTweaks() {
  const activeSet = new Set(modes[selectedMode].enabled);

  tweakGrid.innerHTML = tweaks.map((tweak) => {
    const enabled = activeSet.has(tweak.title) || tweak.title.includes("Protected") || tweak.title.includes("Blocked") || tweak.title.includes("Guard");
    const impact = tweak.impact.map((item) => `<span>${item}</span>`).join("");

    return `
      <article class="tweak-card ${enabled ? "enabled" : ""}" data-title="${tweak.title}" data-tilt>
        <div class="card-top">
          <div class="icon">${tweak.icon}</div>
          <button class="toggle" type="button" aria-label="Toggle ${tweak.title}">
            <span></span>
          </button>
        </div>
        <h3>${tweak.title}</h3>
        <p>${tweak.description}</p>
        <div class="impact">${impact}</div>
      </article>
    `;
  }).join("");

  document.querySelectorAll(".tweak-card .toggle").forEach((button) => {
    button.addEventListener("click", (event) => {
      event.currentTarget.closest(".tweak-card").classList.toggle("enabled");
      updateMeters();
    });
  });

  attachTilt();
  setupRevealCards();
}

function updateMeters() {
  const fps = Number(fpsCap.value);
  const enabledCount = document.querySelectorAll(".tweak-card.enabled").length || modes[selectedMode].enabled.length;
  const baseStability = modes[selectedMode].stability;
  const capPenalty = fps > 880 ? Math.round((fps - 880) / 18) : 0;
  const stabilityBonus = fps >= 820 && fps <= 880 ? 5 : 0;
  const stability = Math.max(52, Math.min(98, baseStability + enabledCount + stabilityBonus - capPenalty));
  const frameTime = 1000 / fps;
  const displayScanEstimate = 1000 / 500 / 2;
  const engineOverhead = 0.22;
  const stabilityPenalty = (100 - stability) / 90;
  const latency = Math.max(1.05, frameTime * 0.55 + displayScanEstimate + engineOverhead + stabilityPenalty);
  const circumference = 326.7;

  animateNumber(displayed.fps, fps, 260, (value) => {
    fpsValue.textContent = Math.round(value);
  });
  animateNumber(displayed.latency, latency, 260, (value) => {
    latencyValue.textContent = `${value.toFixed(1)} ms`;
  });
  animateNumber(displayed.stability, stability, 260, (value) => {
    stabilityValue.textContent = `${Math.round(value)}%`;
  });
  displayed = { fps, latency, stability };
  riskValue.textContent = modes[selectedMode].risk;
  dialProgress.style.strokeDashoffset = `${circumference - (circumference * stability) / 100}`;
}

document.querySelectorAll(".mode").forEach((button) => {
  button.addEventListener("click", () => {
    document.querySelectorAll(".mode").forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    selectedMode = button.dataset.mode;
    renderTweaks();
    updateMeters();
  });
});

fpsCap.addEventListener("input", updateMeters);

copyConfig.addEventListener("click", async () => {
  const text = configSnippet.textContent.trim();
  try {
    await navigator.clipboard.writeText(text);
    showToast("Copied config settings");
  } catch {
    showToast("Select the config text manually");
  }
});

actionButtons.forEach((button) => {
  button.addEventListener("click", async () => {
    const action = button.dataset.action;

    if (!canRunActions) {
      showToast("Open Start Control Center.bat first. Direct file mode is view-only.");
      return;
    }

    const originalText = button.textContent;
    button.disabled = true;
    button.textContent = "Launching...";

    try {
      const response = await fetch(`/api/run/${action}?token=${encodeURIComponent(controlToken)}`);
      const message = await response.text();
      if (!response.ok) throw new Error(message);
      button.textContent = "Launched";
      showToast(message);
      window.setTimeout(() => {
        button.textContent = originalText;
        button.disabled = false;
      }, 1500);
    } catch (error) {
      showToast(`Could not launch action: ${error.message}`);
      button.textContent = originalText;
      button.disabled = false;
    }
  });
});

window.addEventListener("resize", resizeCanvas);
window.addEventListener("pointermove", (event) => {
  mouse.tx = event.clientX;
  mouse.ty = event.clientY;
});

resizeCanvas();
renderTweaks();
updateMeters();
attachTilt();
setupRevealCards();
drawCanvas();
