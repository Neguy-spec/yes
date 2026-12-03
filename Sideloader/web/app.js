/* cubething Sideloader - UI logic */
(() => {
  "use strict";

  const $ = (id) => document.getElementById(id);
  const el = (tag, cls, text) => {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  };

  const state = {
    status: null,
    ipa: null,
    udid: "",
    busy: false,
    setupJob: null,
    installJob: null,
    statusTimer: null,
  };

  const PAGE_META = {
    overview: ["Overview", "Connect an iPhone or iPad to get started."],
    install: ["Install IPA", "Pick a signed app and send it to your device."],
    drivers: ["Drivers", "Install and repair the Apple mobile stack."],
    logs: ["Activity", "Live output from setup and install jobs."],
    about: ["About", "What this app does and how it stays local."],
  };

  /* ------------------------------------------------------------------ api */

  async function api(path, options = {}) {
    let response;
    try {
      response = await fetch(path, {
        headers: { "Content-Type": "application/json" },
        ...options,
      });
    } catch (error) {
      return { ok: false, message: "The local sideloader is not responding." };
    }
    let payload = {};
    try {
      payload = await response.json();
    } catch (error) {
      payload = { ok: false, message: "The sideloader returned an unreadable response." };
    }
    if (!response.ok && payload.ok === undefined) payload.ok = false;
    return payload;
  }

  function post(path, body) {
    return api(path, { method: "POST", body: JSON.stringify(body || {}) });
  }

  /* --------------------------------------------------------------- toasts */

  function toast(title, message, kind = "") {
    const node = el("div", "toast " + kind);
    const body = el("div");
    body.appendChild(el("strong", "", title));
    if (message) body.appendChild(el("span", "", message));
    node.appendChild(body);
    $("toasts").appendChild(node);
    setTimeout(() => {
      node.style.transition = "opacity .3s ease, transform .3s ease";
      node.style.opacity = "0";
      node.style.transform = "translateY(8px)";
      setTimeout(() => node.remove(), 320);
    }, kind === "error" ? 7000 : 4200);
  }

  /* ---------------------------------------------------------------- modal */

  function closeModal() {
    const root = $("modalRoot");
    root.hidden = true;
    root.innerHTML = "";
  }

  function showModal({ icon = "◈", title, text, actions = [] }) {
    const root = $("modalRoot");
    root.innerHTML = "";
    const modal = el("div", "modal");

    const mark = el("div", "modal-icon", icon);
    modal.appendChild(mark);
    modal.appendChild(el("h3", "", title));
    if (text) modal.appendChild(el("p", "", text));

    const row = el("div", "button-row");
    actions.forEach((action) => {
      const button = el(
        "button",
        (action.style === "primary" ? "primary-btn" : "ghost-btn") + " small",
        action.label
      );
      button.addEventListener("click", async () => {
        closeModal();
        if (action.onClick) await action.onClick();
      });
      row.appendChild(button);
    });
    modal.appendChild(row);
    root.appendChild(modal);
    root.hidden = false;
  }

  /* --------------------------------------------------------------- layout */

  function setTab(name) {
    document.querySelectorAll(".nav-item").forEach((item) => {
      item.classList.toggle("active", item.dataset.tab === name);
    });
    document.querySelectorAll(".panel").forEach((panel) => {
      panel.hidden = panel.dataset.panel !== name;
    });
    const meta = PAGE_META[name] || PAGE_META.overview;
    $("pageTitle").textContent = meta[0];
    $("pageSubtitle").textContent = meta[1];
    if (name === "overview" || name === "install" || name === "drivers") {
      refreshStatus(false);
    }
  }

  /* ------------------------------------------------------------- rendering */

  function renderStatus(status) {
    state.status = status;
    if (!status) return;

    $("platformChip").textContent = status.platformLabel || status.platform;
    $("adminChip").hidden = !status.isAdmin;
    $("versionLine").textContent = "v" + status.version + " · " + (status.arch || "");

    const devices = status.devices || [];
    if (!devices.some((device) => device.udid === state.udid)) {
      state.udid = devices.length ? devices[0].udid : "";
    }
    renderConnection(devices);
    renderDeviceSelect(devices);
    const selected = devices.find((device) => device.udid === state.udid) || devices[0];
    renderDevice(selected);
    renderComponents(status);
    renderNearby(status.nearbyIpas || []);
    renderBanners(status);
    renderAbout(status);

    $("refreshBtn").classList.remove("spinning");
  }

  function renderConnection(devices) {
    const pill = $("connPill");
    const text = $("connText");
    pill.classList.remove("online", "offline", "working");
    if (state.busy) {
      pill.classList.add("working");
      text.textContent = "Working";
    } else if (devices.length) {
      pill.classList.add("online");
      text.textContent = devices.length === 1 ? "1 device" : devices.length + " devices";
    } else {
      pill.classList.add("offline");
      text.textContent = "No device";
    }
  }

  function renderDevice(device) {
    const has = Boolean(device);
    $("deviceName").textContent = has ? device.name || "iOS Device" : "No iPhone or iPad";
    const badge = $("deviceStatus");
    badge.textContent = has ? "Connected" : "Offline";
    badge.classList.toggle("on", has);
    $("deviceModel").textContent = has ? device.model || device.productType || "—" : "—";
    $("deviceIOS").textContent = has
      ? (device.productVersion || "—") + (device.buildVersion ? " (" + device.buildVersion + ")" : "")
      : "—";
    $("deviceConn").textContent = has ? device.connection || "USB" : "—";
    $("deviceUDID").textContent = has ? device.udid : "—";
    $("restartDeviceBtn").disabled = !has;
    $("restartDeviceBtn2").disabled = !has;
    if (has && device.error) {
      $("deviceStatus").textContent = "Needs trust";
    }
  }

  function renderDeviceSelect(devices) {
    const select = $("deviceSelect");
    const previous = select.value;
    select.innerHTML = "";
    if (!devices.length) {
      const option = el("option", "", "No device connected");
      option.value = "";
      select.appendChild(option);
      state.udid = "";
    } else {
      devices.forEach((device) => {
        const option = el(
          "option",
          "",
          (device.name || "iOS Device") + " · " + (device.productVersion || device.productType || "iOS")
        );
        option.value = device.udid;
        select.appendChild(option);
      });
      const keep = devices.some((device) => device.udid === previous);
      select.value = keep ? previous : devices[0].udid;
      state.udid = select.value;
    }
    updateInstallButton();
  }

  function componentNode(component) {
    const node = el("div", "component");
    if (component.installed) node.classList.add("ok");
    else if (!component.required) node.classList.add("optional");
    node.appendChild(el("span", "dot"));
    node.appendChild(el("span", "name", component.name));
    const detail = component.detail || (component.installed ? "Ready" : "Missing");
    node.appendChild(el("span", "detail", detail));
    node.title = component.name + " — " + detail;
    return node;
  }

  function renderComponents(status) {
    const strip = $("componentStrip");
    const grid = $("componentGrid");
    strip.innerHTML = "";
    grid.innerHTML = "";
    (status.components || []).forEach((component) => {
      strip.appendChild(componentNode(component));
      grid.appendChild(componentNode(component));
    });
    const missing = (status.components || []).filter((component) => component.required && !component.installed);
    $("driverBadge").hidden = missing.length === 0 && !status.restartRequired;

    $("quickHint").textContent = status.setupReady
      ? "Drivers look good. Pick an IPA to install."
      : "Run driver setup before your first install.";
  }

  function renderBanners(status) {
    $("setupBanner").hidden = Boolean(status.setupReady);
    if (!status.setupReady) {
      const missing = status.missingComponents || [];
      $("setupBannerText").textContent = missing.length
        ? "Missing: " + missing.join(", ") + ". Install the Apple mobile stack once."
        : "Install the Apple mobile stack once, then the app can talk to your iPhone or iPad.";
    }
    $("adminBanner").hidden = Boolean(status.isAdmin) || status.platform !== "windows";
    $("rebootBanner").hidden = !status.restartRequired;
  }

  function renderAbout(status) {
    $("aboutVersion").textContent = status.version;
    $("aboutPlatform").textContent = status.platformLabel + " · " + (status.arch || "");
    $("aboutData").textContent = status.dataDir || "—";
  }

  function renderNearby(items) {
    const list = $("nearbyList");
    list.innerHTML = "";
    if (!items.length) {
      list.appendChild(el("div", "empty-row", "IPA files next to the app will show up here."));
      return;
    }
    items.forEach((item) => {
      const row = el("button", "ipa-row");
      row.type = "button";
      row.appendChild(el("span", "glyph", "◈"));
      const info = el("span", "info");
      info.appendChild(el("strong", "", item.name));
      info.appendChild(el("span", "", item.bundleIdentifier || item.path));
      row.appendChild(info);
      const pill = el("span", "pill" + (item.signed ? " ok" : ""), item.signed ? "Signed" : "Unsigned");
      row.appendChild(pill);
      row.addEventListener("click", () => {
        setTab("install");
        inspectPath(item.path);
      });
      list.appendChild(row);
    });
  }

  /* --------------------------------------------------------------- status */

  async function refreshStatus(force = true) {
    try {
      const payload = await api("/api/status" + (force ? "?refresh=1" : ""));
      if (payload.ok && payload.status) renderStatus(payload.status);
    } catch (error) {
      $("connPill").className = "conn-pill offline";
      $("connText").textContent = "Backend offline";
    }
  }

  /* ------------------------------------------------------------------ ipa */

  function renderIpa(info) {
    state.ipa = info && info.valid ? info : null;
    const preview = $("ipaPreview");
    if (!state.ipa) {
      preview.hidden = true;
      $("signWarning").hidden = true;
      $("installBtn").disabled = true;
      return;
    }
    preview.hidden = false;
    $("ipaName").textContent = info.displayName || info.name;
    $("ipaBundle").textContent = info.bundleIdentifier || info.path;
    $("ipaVersion").textContent = "v" + (info.version || "?") + (info.build ? " (" + info.build + ")" : "");
    $("ipaSize").textContent = info.sizeLabel;
    const signBadge = $("ipaSigned");
    signBadge.textContent = info.signed ? "Signed" : "Unsigned";
    signBadge.className = "mini-badge sign " + (info.signed ? "signed" : "unsigned");
    $("signWarning").hidden = Boolean(info.signed);
    $("pathInput").value = info.path;
    updateInstallButton();
  }

  async function inspectPath(path) {
    if (!path) return;
    const payload = await api("/api/ipa?path=" + encodeURIComponent(path));
    if (payload.ok && payload.ipa && payload.ipa.valid) {
      renderIpa(payload.ipa);
      toast("IPA loaded", payload.ipa.displayName || payload.ipa.name);
    } else {
      renderIpa(null);
      toast("Could not read that IPA", (payload.ipa && payload.ipa.error) || payload.message || "Unknown error", "error");
    }
  }

  function updateInstallButton() {
    const hasDevice = Boolean($("deviceSelect").value);
    $("installBtn").disabled = !state.ipa || !hasDevice || state.installJob !== null;
  }

  function uploadFile(file) {
    if (!file) return;
    if (!file.name.toLowerCase().endsWith(".ipa")) {
      toast("Not an IPA", "Choose a file that ends in .ipa", "error");
      return;
    }
    state.busy = true;
    renderConnection(state.status ? state.status.devices || [] : []);
    $("uploadBar").hidden = false;
    $("uploadFill").style.width = "0%";

    const request = new XMLHttpRequest();
    request.open("POST", "/api/upload?name=" + encodeURIComponent(file.name));
    request.upload.addEventListener("progress", (event) => {
      if (event.lengthComputable) {
        const percent = Math.round((event.loaded / event.total) * 100);
        $("uploadFill").style.width = percent + "%";
      }
    });
    request.addEventListener("load", () => {
      state.busy = false;
      $("uploadBar").hidden = true;
      let payload = {};
      try { payload = JSON.parse(request.responseText); } catch (error) { payload = {}; }
      if (request.status >= 200 && request.status < 300 && payload.ok) {
        renderIpa(payload.ipa);
        toast("Upload ready", file.name + " · " + payload.sizeLabel);
      } else {
        toast("Upload failed", payload.message || "Try again", "error");
      }
      renderConnection(state.status ? state.status.devices || [] : []);
    });
    request.addEventListener("error", () => {
      state.busy = false;
      $("uploadBar").hidden = true;
      toast("Upload failed", "The local sideloader is not responding.", "error");
      renderConnection(state.status ? state.status.devices || [] : []);
    });
    request.send(file);
  }

  /* ------------------------------------------------------------------ jobs */

  function appendLog(preId, lines) {
    if (!lines || !lines.length) return;
    const node = $(preId);
    const prefix = node.dataset.initialized ? "" : "";
    if (!node.dataset.initialized) {
      node.textContent = "";
      node.dataset.initialized = "1";
    }
    node.textContent += (node.textContent ? "\n" : "") + lines.join("\n");
    while (node.textContent.length > 120000) {
      node.textContent = node.textContent.slice(-100000);
    }
    node.scrollTop = node.scrollHeight;

    const global = $("globalLog");
    if (!global.dataset.initialized) {
      global.textContent = "";
      global.dataset.initialized = "1";
    }
    global.textContent += (global.textContent ? "\n" : "") + lines.join("\n");
    global.scrollTop = global.scrollHeight;
  }

  function watchJob(jobId, kind, sinceRef) {
    return new Promise((resolve) => {
      const tick = async () => {
        let payload;
        try {
          payload = await api("/api/jobs/" + jobId + "?since=" + sinceRef.value);
        } catch (error) {
          resolve({ ok: false, message: "Lost contact with the sideloader." });
          return;
        }
        if (!payload.ok || !payload.job) {
          resolve({ ok: false, message: payload.message || "Job not found." });
          return;
        }
        const job = payload.job;
        sinceRef.value = job.next;
        appendLog(kind === "setup" ? "setupLog" : "installLog", job.logs);
        updateJobProgress(kind, job);
        if (job.status === "succeeded") {
          resolve({ ok: true, result: job.result || {} });
          return;
        }
        if (job.status === "failed") {
          resolve({ ok: false, message: job.error || "The job failed." });
          return;
        }
        setTimeout(tick, job.logs.length ? 400 : 900);
      };
      tick();
    });
  }

  function updateJobProgress(kind, job) {
    const bar = $(kind === "setup" ? "setupProgress" : "installProgress");
    const text = $(kind === "setup" ? "setupStatusText" : "installStatusText");
    const wrap = $(kind === "setup" ? "setupStatus" : "installStatus");
    wrap.hidden = false;
    const seconds = Math.round(job.elapsed || 0);
    if (job.status === "succeeded") {
      bar.classList.remove("indeterminate");
      bar.style.width = "100%";
      text.textContent = "Done in " + seconds + "s";
    } else if (job.status === "failed") {
      bar.classList.remove("indeterminate");
      bar.style.width = "100%";
      bar.style.background = "linear-gradient(90deg, #ff6b7a, #ff9aa4)";
      text.textContent = "Failed after " + seconds + "s";
    } else {
      bar.classList.add("indeterminate");
      text.textContent = kind === "setup" ? "Installing the Apple stack · " + seconds + "s" : "Installing · " + seconds + "s";
    }
  }

  /* ----------------------------------------------------------------- setup */

  async function runSetup() {
    if (state.setupJob) return;
    state.setupJob = "starting";
    state.busy = true;
    setTab("drivers");
    $("setupLog").textContent = "Starting setup…";
    $("setupLog").dataset.initialized = "1";
    $("setupBtn").disabled = true;
    $("setupStatus").hidden = false;
    $("setupProgress").classList.add("indeterminate");
    $("setupProgress").style.background = "";
    $("setupStatusText").textContent = "Starting…";
    renderConnection(state.status ? state.status.devices || [] : []);

    let payload;
    try {
      payload = await post("/api/setup");
    } catch (error) {
      state.busy = false;
      state.setupJob = null;
      $("setupBtn").disabled = false;
      toast("Setup could not start", "The local sideloader is not responding.", "error");
      return;
    }
    if (!payload.ok || !payload.jobId) {
      state.busy = false;
      state.setupJob = null;
      $("setupBtn").disabled = false;
      toast("Setup could not start", payload.message || "Unknown error", "error");
      return;
    }

    const result = await watchJob(payload.jobId, "setup", { value: 0 });
    state.busy = false;
    state.setupJob = null;
    $("setupBtn").disabled = false;
    await refreshStatus(true);

    if (!result.ok) {
      toast("Setup failed", result.message, "error");
      return;
    }
    const data = result.result || {};
    if (data.ok === false || data.needsAdmin) {
      if (data.needsAdmin) {
        showModal({
          icon: "!",
          title: "Administrator rights required",
          text: data.message || "Relaunch the sideloader as administrator to install Apple drivers.",
          actions: [
            { label: "Relaunch as admin", style: "primary", onClick: relaunchAsAdmin },
            { label: "Later" },
          ],
        });
      } else {
        toast("Setup failed", data.message || "Check the setup log for the failing step.", "error");
      }
      return;
    }
    if (data.needsRestart) {
      showModal({
        icon: "↻",
        title: "Restart to finish setup",
        text: "Windows queued the new Apple USB drivers. Restart the computer now so the iPhone can be detected.",
        actions: [
          { label: "Restart computer", style: "primary", onClick: restartComputer },
          { label: "I'll restart later" },
        ],
      });
      toast("Setup complete", "Restart the computer to finish driver installation.", "success");
    } else {
      toast("Setup complete", data.message || "Apple drivers are installed.", "success");
    }
  }

  async function relaunchAsAdmin() {
    const payload = await post("/api/elevate");
    if (payload.ok) {
      toast("Relaunching", "Approve the administrator prompt to continue.");
    } else {
      toast("Could not elevate", payload.message || "Close the app and run it as administrator.", "error");
    }
  }

  /* --------------------------------------------------------------- install */

  async function runInstall() {
    if (!state.ipa || state.installJob) return;
    const udid = $("deviceSelect").value;
    if (!udid) {
      toast("No device", "Connect and unlock an iPhone or iPad first.", "error");
      return;
    }
    state.installJob = "starting";
    state.busy = true;
    $("installLog").textContent = "Installing " + (state.ipa.displayName || state.ipa.name) + "…";
    $("installLog").dataset.initialized = "1";
    $("installProgress").classList.add("indeterminate");
    $("installProgress").style.background = "";
    $("installProgress").style.width = "8%";
    $("installStatus").hidden = false;
    $("installStatusText").textContent = "Starting…";
    updateInstallButton();
    renderConnection(state.status ? state.status.devices || [] : []);

    const payload = await post("/api/install", {
      path: state.ipa.path,
      udid,
      force: $("forceCheck").checked,
    }).catch(() => null);
    if (!payload || !payload.ok || !payload.jobId) {
      state.busy = false;
      state.installJob = null;
      updateInstallButton();
      toast("Install could not start", (payload && payload.message) || "The local sideloader is not responding.", "error");
      return;
    }

    const result = await watchJob(payload.jobId, "install", { value: 0 });
    state.busy = false;
    state.installJob = null;
    updateInstallButton();
    await refreshStatus(true);

    if (!result.ok) {
      toast("Install failed", result.message, "error");
      return;
    }
    const data = result.result || {};
    if (data.ok === false) {
      if (data.code === "unsigned") {
        showModal({
          icon: "✎",
          title: "This IPA is not signed",
          text: data.message || "Sign it with Sideloadly, or force an install on a jailbroken device.",
          actions: [
            { label: "Open Sideloadly", style: "primary", onClick: openSideloadly },
            { label: "Close" },
          ],
        });
      } else {
        toast("Install failed", data.message || "Check the install log for details.", "error");
      }
      return;
    }

    toast("Installed", data.message || "The app is on your device.", "success");
    showModal({
      icon: "↻",
      title: "Restart the device?",
      text: "The app installed successfully. iOS sometimes needs a restart before the new icon appears on the home screen.",
      actions: [
        { label: "Restart device", style: "primary", onClick: restartDevice },
        { label: "Not now" },
      ],
    });
  }

  /* -------------------------------------------------------------- restarts */

  async function restartDevice() {
    const payload = await post("/api/restart-device", { udid: $("deviceSelect").value || state.udid });
    if (payload.ok) toast("Restarting device", payload.message || "The iPhone will reboot now.", "success");
    else toast("Could not restart", payload.message || "Unlock and trust the device.", "error");
  }

  async function restartComputer() {
    const payload = await post("/api/restart-computer");
    if (payload.ok) toast("Restarting computer", payload.message, "success");
    else toast("Could not restart", payload.message || "Restart Windows manually.", "error");
  }

  function confirmRestartComputer() {
    showModal({
      icon: "↻",
      title: "Restart this computer?",
      text: "Save your work first. Windows will restart in 10 seconds.",
      actions: [
        { label: "Restart now", style: "primary", onClick: restartComputer },
        { label: "Cancel" },
      ],
    });
  }

  async function confirmRestartDevice() {
    showModal({
      icon: "↻",
      title: "Restart the connected device?",
      text: "The iPhone or iPad will reboot and briefly disconnect.",
      actions: [
        { label: "Restart device", style: "primary", onClick: restartDevice },
        { label: "Cancel" },
      ],
    });
  }

  /* --------------------------------------------------------------- helpers */

  async function openSideloadly() {
    const payload = await post("/api/open-sideloadly");
    if (payload.ok) toast("Sideloadly", payload.message || "Opened the signing helper.", "success");
    else toast("Sideloadly not found", payload.message || "Install it from sideloadly.io.", "error");
  }

  async function quitApp() {
    showModal({
      icon: "✕",
      title: "Quit the sideloader?",
      text: "The local server will stop. You can restart it any time.",
      actions: [
        { label: "Quit", style: "primary", onClick: async () => { await post("/api/quit"); setTimeout(() => window.close(), 400); } },
        { label: "Stay" },
      ],
    });
  }

  /* ----------------------------------------------------------------- wiring */

  function wire() {
    document.querySelectorAll(".nav-item").forEach((item) => {
      item.addEventListener("click", () => setTab(item.dataset.tab));
    });
    document.querySelectorAll("[data-go]").forEach((item) => {
      item.addEventListener("click", () => setTab(item.dataset.go));
    });
    document.querySelectorAll("[data-clear]").forEach((item) => {
      item.addEventListener("click", () => {
        const node = $(item.dataset.clear);
        node.textContent = "Cleared.";
        node.dataset.initialized = "1";
      });
    });

    $("refreshBtn").addEventListener("click", () => {
      $("refreshBtn").classList.add("spinning");
      refreshStatus(true);
    });
    $("refreshDeviceBtn").addEventListener("click", () => refreshStatus(true));
    $("restartDeviceBtn").addEventListener("click", confirmRestartDevice);
    $("restartDeviceBtn2").addEventListener("click", confirmRestartDevice);
    $("restartComputerBtn").addEventListener("click", confirmRestartComputer);
    $("setupBtn").addEventListener("click", runSetup);
    $("relaunchBtn").addEventListener("click", relaunchAsAdmin);
    $("installBtn").addEventListener("click", runInstall);
    $("openSideloadlyBtn").addEventListener("click", openSideloadly);
    $("openSideloadlyBtn2").addEventListener("click", openSideloadly);
    $("quitBtn").addEventListener("click", quitApp);
    $("quitBtn2").addEventListener("click", quitApp);

    $("deviceSelect").addEventListener("change", () => {
      state.udid = $("deviceSelect").value;
      updateInstallButton();
    });

    $("loadPathBtn").addEventListener("click", () => inspectPath($("pathInput").value.trim()));
    $("pathInput").addEventListener("keydown", (event) => {
      if (event.key === "Enter") inspectPath($("pathInput").value.trim());
    });
    $("clearIpaBtn").addEventListener("click", () => {
      renderIpa(null);
      $("pathInput").value = "";
      $("installStatus").hidden = true;
      $("installProgress").classList.remove("indeterminate");
    });

    const dropZone = $("dropZone");
    const fileInput = $("fileInput");
    dropZone.addEventListener("click", () => fileInput.click());
    dropZone.addEventListener("keydown", (event) => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        fileInput.click();
      }
    });
    fileInput.addEventListener("change", () => {
      uploadFile(fileInput.files && fileInput.files[0]);
      fileInput.value = "";
    });
    ["dragenter", "dragover"].forEach((name) => {
      dropZone.addEventListener(name, (event) => {
        event.preventDefault();
        dropZone.classList.add("drag");
      });
    });
    ["dragleave", "drop"].forEach((name) => {
      dropZone.addEventListener(name, (event) => {
        event.preventDefault();
        dropZone.classList.remove("drag");
      });
    });
    dropZone.addEventListener("drop", (event) => {
      const file = event.dataTransfer && event.dataTransfer.files && event.dataTransfer.files[0];
      uploadFile(file);
    });

    document.addEventListener("dragover", (event) => event.preventDefault());
    document.addEventListener("drop", (event) => event.preventDefault());

    $("downloadLogBtn").addEventListener("click", () => {
      const blob = new Blob([$("globalLog").textContent], { type: "text/plain" });
      const link = document.createElement("a");
      link.href = URL.createObjectURL(blob);
      link.download = "cubething-sideloader.log";
      link.click();
      setTimeout(() => URL.revokeObjectURL(link.href), 2000);
    });
    $("clearGlobalLogBtn").addEventListener("click", () => {
      $("globalLog").textContent = "Cleared.";
      $("globalLog").dataset.initialized = "1";
    });

    $("modalRoot").addEventListener("click", (event) => {
      if (event.target === $("modalRoot")) closeModal();
    });
    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape") closeModal();
    });

    const clock = () => {
      const now = new Date();
      const hours = String(now.getHours()).padStart(2, "0");
      const minutes = String(now.getMinutes()).padStart(2, "0");
      $("phoneTime").textContent = hours + ":" + minutes;
    };
    clock();
    setInterval(clock, 30000);
  }

  async function boot() {
    wire();
    await refreshStatus(true);
    state.statusTimer = setInterval(() => {
      if (!state.busy) refreshStatus(true);
    }, 6000);
  }

  document.addEventListener("DOMContentLoaded", boot);
})();
