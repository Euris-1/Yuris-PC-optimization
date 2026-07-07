const canvas = document.getElementById("performanceCanvas");
const ctx = canvas.getContext("2d");
const toast = document.getElementById("toast");
const actionButtons = document.querySelectorAll(".action-button");
const viewButtons = document.querySelectorAll("[data-view]");
const viewPanels = document.querySelectorAll("[data-view-panel]");
const query = new URLSearchParams(window.location.search);
const controlToken = query.get("token");
const desktopBridge = window.coldTweaks;
const canRunActions = Boolean(desktopBridge) || (window.location.protocol.startsWith("http") && controlToken);
const root = document.documentElement;
const ambientVideo = document.querySelector(".ambient-video");
const benchmarkOverviewState = document.getElementById("benchmarkOverviewState");
const overviewAverageFps = document.getElementById("overviewAverageFps");
const overviewOnePercentLow = document.getElementById("overviewOnePercentLow");
const overviewP99FrameTime = document.getElementById("overviewP99FrameTime");
const benchmarkVerdict = document.getElementById("benchmarkVerdict");
const benchmarkVerdictDetail = document.getElementById("benchmarkVerdictDetail");
const benchmarkAverageFps = document.getElementById("benchmarkAverageFps");
const benchmarkOnePercentLow = document.getElementById("benchmarkOnePercentLow");
const benchmarkP99 = document.getElementById("benchmarkP99");
const benchmarkDeviation = document.getElementById("benchmarkDeviation");
const benchmarkAverageDelta = document.getElementById("benchmarkAverageDelta");
const benchmarkLowDelta = document.getElementById("benchmarkLowDelta");
const benchmarkP99Delta = document.getElementById("benchmarkP99Delta");
const benchmarkDeviationDelta = document.getElementById("benchmarkDeviationDelta");
const refreshBenchmark = document.getElementById("refreshBenchmark");

let particles = [];
let toastTimer = 0;
let mouse = {
  x: window.innerWidth * 0.5,
  y: window.innerHeight * 0.5,
  tx: window.innerWidth * 0.5,
  ty: window.innerHeight * 0.5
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

  particles = Array.from({ length: Math.min(42, Math.floor(window.innerWidth / 36)) }, () => ({
    x: Math.random() * window.innerWidth,
    y: Math.random() * window.innerHeight,
    vx: (Math.random() - 0.5) * 0.45,
    vy: (Math.random() - 0.5) * 0.45,
    size: 1 + Math.random() * 2.5
  }));
}

function drawSignalWave() {
  const yBase = window.innerHeight * 0.76;
  const time = performance.now() / 540;
  const stability = 0.92;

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

function drawCanvas() {
  mouse.x += (mouse.tx - mouse.x) * 0.08;
  mouse.y += (mouse.ty - mouse.y) * 0.08;
  root.style.setProperty("--mouse-x", `${mouse.x}px`);
  root.style.setProperty("--mouse-y", `${mouse.y}px`);
  root.style.setProperty("--parallax-x", `${(mouse.x - window.innerWidth / 2) / 36}px`);
  root.style.setProperty("--parallax-y", `${(mouse.y - window.innerHeight / 2) / 36}px`);

  ctx.clearRect(0, 0, window.innerWidth, window.innerHeight);
  const speed = 0.68;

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
        ctx.strokeStyle = `rgba(229, 89, 145, ${alpha})`;
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(point.x, point.y);
        ctx.lineTo(other.x, other.y);
        ctx.stroke();
      }
    }

    ctx.fillStyle = index % 4 === 0 ? "rgba(202, 181, 255, 0.46)" : "rgba(255, 68, 108, 0.5)";
    ctx.beginPath();
    ctx.arc(point.x, point.y, point.size, 0, Math.PI * 2);
    ctx.fill();
  });

  drawSignalWave();
  if (!document.hidden) requestAnimationFrame(drawCanvas);
}

function attachTilt() {
  document.querySelectorAll("[data-tilt]").forEach((card) => {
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
  const cards = document.querySelectorAll(".reveal-card, .command-card, .timeline div");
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

function formatDelta(value, suffix = "%") {
  const number = Number(value);
  if (!Number.isFinite(number)) return "Awaiting data";
  const sign = number > 0 ? "+" : "";
  return sign + number.toFixed(2) + suffix;
}

async function loadBenchmarkComparison() {
  let result;
  if (desktopBridge && typeof desktopBridge.getBenchmarkComparison === "function") {
    result = await desktopBridge.getBenchmarkComparison();
  } else if (canRunActions) {
    const response = await fetch("/api/benchmark?token=" + encodeURIComponent(controlToken));
    result = await response.json();
  } else {
    benchmarkVerdictDetail.textContent = "Open the desktop app or control center to load benchmark results.";
    return;
  }

  if (!result.available) {
    benchmarkVerdict.textContent = "No comparison captured";
    benchmarkVerdictDetail.textContent = result.message;
    return;
  }

  const comparison = result.data;
  const optimized = comparison.Optimized;
  benchmarkVerdict.textContent = "FPS " + comparison.FPSVerdict + " / Smoothness " + comparison.SmoothnessVerdict;
  benchmarkVerdict.dataset.state = comparison.FPSVerdict === "Regressed" || comparison.SmoothnessVerdict === "Regressed"
    ? "regressed"
    : comparison.FPSVerdict === "Improved" || comparison.SmoothnessVerdict === "Improved"
      ? "improved"
      : "neutral";
  benchmarkVerdictDetail.textContent = "Compared " + comparison.Baseline.Frames + " baseline frames with " + optimized.Frames + " optimized frames.";

  benchmarkAverageFps.textContent = optimized.AverageFPS.toFixed(1);
  benchmarkOnePercentLow.textContent = optimized.OnePercentLowFPS.toFixed(1);
  benchmarkP99.textContent = optimized.P99FrameTimeMs.toFixed(2) + " ms";
  benchmarkDeviation.textContent = optimized.FrameTimeStdDevMs.toFixed(2) + " ms";
  benchmarkAverageDelta.textContent = formatDelta(comparison.AverageFPSChangePct) + " vs baseline";
  benchmarkLowDelta.textContent = formatDelta(comparison.OnePercentLowChangePct) + " vs baseline";
  benchmarkP99Delta.textContent = formatDelta(comparison.P99FrameTimeChangePct) + " vs baseline";
  benchmarkDeviationDelta.textContent = formatDelta(comparison.FrameTimeDeviationChangePct) + " vs baseline";

  benchmarkOverviewState.textContent = comparison.FPSVerdict + " FPS / " + comparison.SmoothnessVerdict + " smoothness";
  overviewAverageFps.textContent = optimized.AverageFPS.toFixed(1);
  overviewOnePercentLow.textContent = optimized.OnePercentLowFPS.toFixed(1);
  overviewP99FrameTime.textContent = optimized.P99FrameTimeMs.toFixed(2) + " ms";
}

refreshBenchmark?.addEventListener("click", async () => {
  refreshBenchmark.disabled = true;
  try {
    await loadBenchmarkComparison();
    showToast("Benchmark results refreshed");
  } finally {
    refreshBenchmark.disabled = false;
  }
});

document.addEventListener("visibilitychange", () => {
  if (document.hidden) {
    ambientVideo?.pause();
  } else {
    ambientVideo?.play().catch(() => {});
    drawCanvas();
  }
});

actionButtons.forEach((button) => {
  button.addEventListener("click", async () => {
    const action = button.dataset.action;

    if (!canRunActions) {
      showToast("Open Start Desktop App.bat or Start Control Center.bat first. Direct file mode is view-only.");
      return;
    }

    const originalText = button.textContent;
    button.disabled = true;
    button.textContent = "Launching...";

    try {
      let message;
      if (desktopBridge) {
        const result = await desktopBridge.runAction(action);
        if (!result.ok) throw new Error(result.message);
        message = result.message;
      } else {
        const response = await fetch(`/api/run/${action}?token=${encodeURIComponent(controlToken)}`);
        message = await response.text();
        if (!response.ok) throw new Error(message);
      }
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
attachTilt();
setupRevealCards();
loadBenchmarkComparison();
drawCanvas();
