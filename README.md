```html
<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover" />
  <title>Fort Royale — fortroyale.com | 3D Battle Royale & Build Shooter</title>
  <meta name="description" content="Spiele Fort Royale (fortroyale.com) direkt im Browser – 3D Battle Royale mit Bauen, Editieren, Cones, Null Bauen & Multiplayer-Party!" />
  <!-- Zuverlässiges Three.js r128 CDN -->
  <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
  <link href="https://fonts.googleapis.com/css2?family=Luckiest+Guy&family=Rubik:ital,wght@0,600;0,800;1,800&display=swap" rel="stylesheet">
  <style>
    * {
      box-sizing: border-box;
      user-select: none;
      -webkit-user-select: none;
      -webkit-touch-callout: none;
      touch-action: none;
      margin: 0;
      padding: 0;
    }

    input {
      user-select: text;
      -webkit-user-select: text;
      touch-action: auto;
    }

    html, body {
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: #0b132b;
      font-family: 'Rubik', sans-serif;
    }

    #game-canvas {
      display: block;
      width: 100%;
      height: 100%;
      position: fixed;
      inset: 0;
      z-index: 1;
    }

    /* =========================================
       TOAST / BENACHRICHTIGUNG
       ========================================= */
    #toast-msg {
      position: fixed;
      top: 16px;
      left: 50%;
      transform: translateX(-50%) translateY(-24px);
      background: linear-gradient(90deg, #0284c7, #2563eb);
      border: 2px solid #bae6fd;
      color: #fff;
      font-weight: 800;
      font-size: 13px;
      padding: 9px 18px;
      border-radius: 12px;
      box-shadow: 0 8px 24px rgba(0, 0, 0, 0.55);
      z-index: 120;
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.2s ease, transform 0.2s ease;
      text-align: center;
      max-width: 92vw;
    }
    #toast-msg.show {
      opacity: 1;
      transform: translateX(-50%) translateY(0);
    }

    /* =========================================
       DOMAIN / LIVE-SCHALTEN MODAL (fortroyale.com)
       ========================================= */
    #domain-modal {
      position: fixed;
      inset: 0;
      z-index: 110;
      background: rgba(7, 13, 28, 0.85);
      backdrop-filter: blur(8px);
      display: none;
      align-items: center;
      justify-content: center;
      padding: 16px;
      pointer-events: auto;
    }

    .domain-card {
      background: linear-gradient(180deg, #1e293b, #0f172a);
      border: 2.5px solid #38bdf8;
      border-radius: 20px;
      padding: 20px;
      max-width: 460px;
      width: 100%;
      color: #f8fafc;
      box-shadow: 0 20px 50px rgba(0, 0, 0, 0.7);
      display: flex;
      flex-direction: column;
      gap: 12px;
    }

    .domain-card h2 {
      font-family: 'Luckiest Guy', cursive;
      font-size: 28px;
      color: #ffe600;
      letter-spacing: 1px;
      text-shadow: 0 3px 0 #92400e;
    }

    .domain-step {
      background: rgba(15, 23, 42, 0.85);
      border-left: 3px solid #38bdf8;
      padding: 9px 12px;
      border-radius: 8px;
      font-size: 12.5px;
      line-height: 1.4;
      color: #e2e8f0;
    }

    .domain-close-btn {
      font-family: 'Luckiest Guy', cursive;
      font-size: 20px;
      letter-spacing: 1px;
      padding: 10px 20px;
      border-radius: 12px;
      border: 2px solid #fef08a;
      background: linear-gradient(180deg, #ffe600, #eab308);
      color: #0f172a;
      cursor: pointer;
      align-self: flex-end;
    }

    /* =========================================
       FORT ROYALE 3D LOBBY OVERLAY
       ========================================= */
    #lobby-screen {
      position: fixed;
      inset: 0;
      z-index: 40;
      pointer-events: none;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      padding: max(12px, env(safe-area-inset-top)) max(14px, env(safe-area-inset-right)) max(14px, env(safe-area-inset-bottom)) max(14px, env(safe-area-inset-left));
      background: radial-gradient(circle at 50% 42%, rgba(14, 165, 233, 0.02) 0%, rgba(9, 14, 28, 0.48) 100%);
    }

    .lobby-top {
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: flex-start;
      gap: 10px;
      width: 100%;
    }

    .lobby-logo-box {
      pointer-events: auto;
      display: flex;
      flex-direction: column;
      align-items: flex-start;
    }

    .domain-bar-pill {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      background: rgba(15, 23, 42, 0.92);
      border: 1.5px solid #38bdf8;
      color: #bae6fd;
      font-size: 11px;
      font-weight: 800;
      letter-spacing: 0.6px;
      padding: 4px 10px;
      border-radius: 999px;
      margin-bottom: 5px;
      box-shadow: 0 4px 12px rgba(2, 132, 199, 0.4);
      cursor: pointer;
    }

    .domain-bar-pill .dot-live {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #4ade80;
      box-shadow: 0 0 8px #4ade80;
    }

    .lobby-title {
      font-family: 'Luckiest Guy', cursive;
      font-size: clamp(32px, 5.5vw, 54px);
      color: #ffe600;
      letter-spacing: 2px;
      line-height: 0.92;
      text-shadow: 0 4px 0 #b45309, 0 8px 20px rgba(0, 0, 0, 0.65);
    }

    .lobby-sub {
      color: #e0f2fe;
      font-size: 12px;
      font-weight: 800;
      margin-top: 3px;
      text-shadow: 0 2px 4px rgba(0,0,0,0.85);
    }

    /* Party, Skin-Locker & Freunde Einladen Panel */
    .party-panel {
      pointer-events: auto;
      background: rgba(12, 20, 38, 0.88);
      border: 2px solid rgba(56, 189, 248, 0.55);
      border-radius: 16px;
      padding: 10px 12px;
      backdrop-filter: blur(8px);
      width: min(385px, 100%);
      box-shadow: 0 10px 28px rgba(0, 0, 0, 0.55);
      display: flex;
      flex-direction: column;
      gap: 7px;
    }

    .party-header-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 6px;
    }

    .room-code-pill {
      background: rgba(2, 132, 199, 0.3);
      border: 1.5px solid #38bdf8;
      color: #ffe600;
      font-size: 11.5px;
      font-weight: 800;
      padding: 4px 8px;
      border-radius: 8px;
      letter-spacing: 0.6px;
    }

    .invite-btn {
      background: linear-gradient(180deg, #38bdf8, #0284c7);
      border: 1.5px solid #bae6fd;
      color: #fff;
      font-size: 10.5px;
      font-weight: 800;
      padding: 5px 9px;
      border-radius: 8px;
      cursor: pointer;
      box-shadow: 0 3px 0 #075985;
    }
    .invite-btn:active {
      transform: translateY(2px);
      box-shadow: 0 1px 0 #075985;
    }

    .profile-row {
      display: flex;
      align-items: center;
      gap: 6px;
    }

    .lobby-input {
      background: rgba(15, 23, 42, 0.95);
      border: 1.5px solid rgba(255, 255, 255, 0.28);
      border-radius: 8px;
      color: #fff;
      font-family: 'Rubik', sans-serif;
      font-weight: 800;
      font-size: 12px;
      padding: 5px 9px;
      outline: none;
      width: 100%;
    }
    .lobby-input:focus {
      border-color: #38bdf8;
    }

    .skin-selector-bar {
      display: grid;
      grid-template-columns: repeat(6, 1fr);
      gap: 4px;
    }

    .skin-card {
      background: rgba(30, 41, 59, 0.9);
      border: 2px solid rgba(255, 255, 255, 0.2);
      border-radius: 9px;
      padding: 4px 2px;
      display: flex;
      flex-direction: column;
      align-items: center;
      cursor: pointer;
      transition: transform 0.1s ease, border-color 0.1s ease;
    }

    .skin-card.active {
      border-color: #ffe600;
      background: linear-gradient(180deg, rgba(250, 204, 21, 0.3), rgba(30, 41, 59, 0.95));
      transform: translateY(-2px);
      box-shadow: 0 0 10px rgba(255, 230, 0, 0.45);
    }

    .skin-swatch-circle {
      width: 17px;
      height: 17px;
      border-radius: 50%;
      border: 1.5px solid #fff;
      margin-bottom: 2px;
    }

    .skin-card-name {
      font-size: 8px;
      font-weight: 800;
      color: #f8fafc;
      text-transform: uppercase;
      text-align: center;
      line-height: 1.05;
    }

    .join-row {
      display: flex;
      gap: 6px;
    }

    .join-btn {
      background: linear-gradient(180deg, #4ade80, #16a34a);
      border: 1.5px solid #bbf7d0;
      color: #052e16;
      font-weight: 800;
      font-size: 11px;
      padding: 5px 10px;
      border-radius: 8px;
      cursor: pointer;
      white-space: nowrap;
      box-shadow: 0 3px 0 #14532d;
    }

    .party-members-list {
      display: flex;
      flex-direction: column;
      gap: 3px;
      max-height: 74px;
      overflow-y: auto;
    }

    .member-row {
      display: flex;
      justify-content: space-between;
      align-items: center;
      background: rgba(30, 41, 59, 0.78);
      border-radius: 7px;
      padding: 3px 8px;
      font-size: 11px;
      font-weight: 800;
      color: #f8fafc;
    }
    .member-status-ready { color: #4ade80; }

    /* Unten in Lobby */
    .lobby-bottom {
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: flex-end;
      gap: 10px;
      width: 100%;
    }

    .mode-selector-panel {
      pointer-events: auto;
      background: rgba(12, 20, 38, 0.86);
      border: 2px solid rgba(255, 255, 255, 0.22);
      border-radius: 16px;
      padding: 9px;
      backdrop-filter: blur(8px);
      max-width: 420px;
      width: 100%;
      box-shadow: 0 10px 30px rgba(0, 0, 0, 0.55);
    }

    .panel-header {
      font-size: 10px;
      font-weight: 800;
      color: #93c5fd;
      letter-spacing: 1px;
      text-transform: uppercase;
      margin-bottom: 6px;
      display: flex;
      justify-content: space-between;
    }

    .mode-cards {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 8px;
    }

    .mode-card {
      background: linear-gradient(180deg, rgba(30, 41, 59, 0.9), rgba(15, 23, 42, 0.95));
      border: 2.5px solid rgba(255, 255, 255, 0.18);
      border-radius: 12px;
      padding: 8px;
      cursor: pointer;
      transition: transform 0.12s ease, border-color 0.12s ease;
    }

    .mode-card.selected {
      border-color: #38bdf8;
      background: linear-gradient(180deg, rgba(2, 132, 199, 0.45), rgba(15, 23, 42, 0.95));
      box-shadow: 0 0 16px rgba(56, 189, 248, 0.45);
      transform: translateY(-2px);
    }

    .mode-card-badge {
      display: inline-block;
      font-size: 9px;
      font-weight: 800;
      padding: 2px 6px;
      border-radius: 4px;
      background: #0ea5e9;
      color: #fff;
      margin-bottom: 3px;
    }

    .mode-card.zb .mode-card-badge {
      background: #a855f7;
    }

    .mode-card-title {
      font-size: 12.5px;
      font-weight: 800;
      color: #fff;
      line-height: 1.15;
    }

    .mode-card-desc {
      font-size: 10px;
      color: #cbd5e1;
      margin-top: 3px;
      line-height: 1.2;
    }

    .lobby-play-box {
      pointer-events: auto;
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      gap: 7px;
    }

    .lobby-action-row {
      display: flex;
      gap: 8px;
      align-items: center;
    }

    .domain-guide-btn {
      background: rgba(15, 23, 42, 0.9);
      border: 2px solid #38bdf8;
      color: #bae6fd;
      font-size: 11px;
      font-weight: 800;
      padding: 6px 11px;
      border-radius: 10px;
      cursor: pointer;
    }

    .play-btn {
      font-family: 'Luckiest Guy', cursive;
      font-size: clamp(26px, 4.8vw, 36px);
      letter-spacing: 2px;
      padding: 13px 40px;
      border-radius: 16px;
      border: 4px solid #fef08a;
      background: linear-gradient(180deg, #ffe600 0%, #eab308 100%);
      color: #0f172a;
      box-shadow: 0 6px 0 #a16207, 0 14px 28px rgba(0, 0, 0, 0.6);
      cursor: pointer;
      transition: transform 0.08s ease;
    }
    .play-btn:active {
      transform: translateY(4px);
    }

    /* =========================================
       IN-GAME HUD OVERLAY
       ========================================= */
    #hud {
      position: fixed;
      inset: 0;
      z-index: 10;
      pointer-events: none;
      display: none;
    }

    #crosshair {
      position: fixed;
      top: 50%;
      left: 50%;
      width: 26px;
      height: 26px;
      transform: translate(-50%, -50%);
      pointer-events: none;
      z-index: 12;
      display: none;
      transition: width 0.1s ease, height 0.1s ease;
    }
    #crosshair.ads {
      width: 14px;
      height: 14px;
    }

    .ch-line {
      position: absolute;
      background: rgba(255, 255, 255, 0.94);
      box-shadow: 0 0 3px rgba(0, 0, 0, 0.9);
    }
    .ch-top { width: 2px; height: 7px; top: 0; left: 50%; transform: translateX(-50%); }
    .ch-bottom { width: 2px; height: 7px; bottom: 0; left: 50%; transform: translateX(-50%); }
    .ch-left { width: 7px; height: 2px; left: 0; top: 50%; transform: translateY(-50%); }
    .ch-right { width: 7px; height: 2px; right: 0; top: 50%; transform: translateY(-50%); }
    .ch-dot {
      position: absolute;
      width: 3px;
      height: 3px;
      background: #ffe600;
      border-radius: 50%;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
    }

    #hitmarker {
      position: fixed;
      top: 50%;
      left: 50%;
      width: 30px;
      height: 30px;
      transform: translate(-50%, -50%) rotate(45deg) scale(0.7);
      opacity: 0;
      pointer-events: none;
      transition: opacity 0.08s ease, transform 0.08s ease;
      z-index: 13;
    }
    #hitmarker.active {
      opacity: 1;
      transform: translate(-50%, -50%) rotate(45deg) scale(1.15);
    }
    #hitmarker::before, #hitmarker::after {
      content: '';
      position: absolute;
      background: #ff2e4c;
      box-shadow: 0 0 8px #ff2e4c;
    }
    #hitmarker.shield-hit::before, #hitmarker.shield-hit::after {
      background: #38bdf8;
      box-shadow: 0 0 8px #38bdf8;
    }
    #hitmarker::before { width: 100%; height: 3px; top: 13.5px; left: 0; }
    #hitmarker::after { height: 100%; width: 3px; left: 13.5px; top: 0; }

    #top-left {
      position: fixed;
      top: max(12px, env(safe-area-inset-top));
      left: max(12px, env(safe-area-inset-left));
      display: flex;
      flex-direction: column;
      gap: 5px;
    }

    #minimap-wrap {
      width: 100px;
      height: 100px;
      border-radius: 14px;
      border: 3px solid rgba(255, 255, 255, 0.5);
      background: rgba(11, 22, 44, 0.85);
      overflow: hidden;
      box-shadow: 0 6px 18px rgba(0,0,0,0.45);
    }
    #minimap {
      width: 100%;
      height: 100%;
      display: block;
    }

    #poi-banner {
      background: rgba(15, 23, 42, 0.84);
      border-left: 3px solid #ffe600;
      color: #fff;
      font-size: 10.5px;
      font-weight: 800;
      padding: 4px 8px;
      border-radius: 6px;
      letter-spacing: 0.5px;
      text-transform: uppercase;
    }

    #hud-brand-tag {
      font-size: 9.5px;
      font-weight: 800;
      color: #7dd3fc;
      letter-spacing: 0.5px;
      padding-left: 2px;
      text-shadow: 0 1px 2px #000;
    }

    #top-right {
      position: fixed;
      top: max(12px, env(safe-area-inset-top));
      right: max(12px, env(safe-area-inset-right));
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      gap: 6px;
    }

    .stat-row {
      display: flex;
      gap: 6px;
      align-items: center;
    }

    .stat-pill {
      background: rgba(14, 22, 42, 0.85);
      border: 2px solid rgba(255, 255, 255, 0.25);
      border-radius: 10px;
      padding: 5px 10px;
      color: #fff;
      font-weight: 800;
      font-size: 12px;
      display: flex;
      align-items: center;
      gap: 5px;
      box-shadow: 0 3px 10px rgba(0,0,0,0.35);
    }

    .stat-pill span.val {
      color: #ffe600;
      font-size: 14px;
    }

    #fullscreen-btn {
      pointer-events: auto;
      background: rgba(255, 255, 255, 0.18);
      border: 2px solid rgba(255, 255, 255, 0.4);
      color: #fff;
      border-radius: 10px;
      padding: 5px 9px;
      font-weight: 800;
      font-size: 12px;
      cursor: pointer;
    }

    #storm-warning {
      background: linear-gradient(90deg, rgba(148, 0, 211, 0.9), rgba(192, 38, 211, 0.9));
      border: 2px solid #f0abfc;
      color: #fff;
      padding: 4px 10px;
      border-radius: 8px;
      font-size: 12px;
      font-weight: 800;
      display: none;
      animation: pulseWarn 0.7s infinite alternate;
    }

    #killfeed {
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      gap: 4px;
      margin-top: 2px;
    }

    .killfeed-entry {
      background: rgba(15, 23, 42, 0.85);
      border-left: 3px solid #facc15;
      color: #f8fafc;
      font-size: 11px;
      font-weight: 800;
      padding: 3px 8px;
      border-radius: 6px;
      box-shadow: 0 2px 6px rgba(0,0,0,0.4);
    }

    @keyframes pulseWarn {
      from { transform: scale(1); }
      to { transform: scale(1.05); }
    }

    #health-shield-box {
      position: fixed;
      bottom: max(12px, env(safe-area-inset-bottom));
      left: max(14px, env(safe-area-inset-left));
      width: 205px;
      display: flex;
      flex-direction: column;
      gap: 5px;
      z-index: 15;
    }

    .bar-container {
      width: 100%;
      height: 18px;
      background: rgba(10, 16, 30, 0.85);
      border: 2px solid rgba(255, 255, 255, 0.3);
      border-radius: 8px;
      overflow: hidden;
      position: relative;
      box-shadow: 0 3px 8px rgba(0,0,0,0.4);
    }

    .bar-fill {
      height: 100%;
      transition: width 0.12s ease-out;
    }
    #overshield-fill { background: linear-gradient(90deg, #9333ea, #c084fc); width: 100%; }
    #shield-fill { background: linear-gradient(90deg, #0284c7, #38bdf8); width: 100%; }
    #hp-fill { background: linear-gradient(90deg, #16a34a, #4ade80); width: 100%; }

    .bar-text {
      position: absolute;
      inset: 0;
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 8px;
      font-size: 11px;
      font-weight: 800;
      color: #fff;
      text-shadow: 0 1px 2px #000;
    }

    #bottom-center {
      position: fixed;
      bottom: max(10px, env(safe-area-inset-bottom));
      left: 50%;
      transform: translateX(-50%);
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 5px;
      pointer-events: auto;
      z-index: 20;
      max-width: 96vw;
    }

    #wood-counter {
      background: rgba(15, 23, 42, 0.88);
      border: 2px solid #d97706;
      border-radius: 10px;
      padding: 3px 12px;
      color: #fde68a;
      font-weight: 800;
      font-size: 12px;
      display: flex;
      align-items: center;
      gap: 6px;
      box-shadow: 0 3px 10px rgba(0,0,0,0.4);
    }

    #hotbar {
      display: flex;
      gap: 4px;
      background: rgba(15, 23, 42, 0.82);
      padding: 4px;
      border-radius: 14px;
      border: 2px solid rgba(255, 255, 255, 0.25);
    }

    .slot {
      width: clamp(38px, 6.2vw, 46px);
      height: 48px;
      border-radius: 10px;
      background: rgba(30, 41, 59, 0.9);
      border: 2px solid rgba(255, 255, 255, 0.2);
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      color: #fff;
      cursor: pointer;
      position: relative;
      transition: transform 0.1s ease, border-color 0.1s ease;
    }

    .slot.active {
      border-color: #ffe600;
      background: linear-gradient(180deg, rgba(250, 204, 21, 0.38), rgba(30, 41, 59, 0.95));
      transform: translateY(-4px) scale(1.06);
      box-shadow: 0 4px 12px rgba(250, 204, 21, 0.45);
    }

    .slot .icon { font-size: 16px;
