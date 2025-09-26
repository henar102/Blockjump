<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1.0" />
  <title>Voxel Parkour - BlockJump</title>
  <style>
    html,body{margin:0;height:100%;overflow:hidden;background:#111;}
    #overlay {
      position: absolute; left: 10px; top: 10px; z-index: 10; color: white; font-family: sans-serif;
      background: rgba(0,0,0,0.35); padding:8px 10px; border-radius:6px;
    }
    /* Touch-Buttons */
    .touch-left, .touch-right, .touch-jump {
      position: absolute; bottom: 18px; width: 64px; height: 64px; border-radius: 12px;
      background: rgba(255,255,255,0.12); color: white; display:flex; align-items:center; justify-content:center;
      z-index: 10; user-select:none; font-size: 28px;
      border: 2px solid rgba(255,255,255,0.14);
      -webkit-tap-highlight-color: transparent;
    }
    .touch-left { left: 18px; }
    .touch-right { left: 96px; }
    .touch-jump { right: 18px; bottom: 18px; }
    /* small screen adjustments */
    @media (max-width:700px){
      #overlay{font-size:14px}
      .touch-left,.touch-right,.touch-jump{width:56px;height:56px;font-size:24px;border-radius:10px}
    }
  </style>
</head>
<body>
  <div id="overlay">WASD = bewegen • Leertaste = springen • Tippe für Touch</div>
  <div class="touch-left" id="touchLeft">◀</div>
  <div class="touch-right" id="touchRight">▶</div>
  <div class="touch-jump" id="touchJump">⤴</div>

  <script type="module">
    import * as THREE from 'https://cdn.skypack.dev/three@0.150.1';

    // --------- Basis Szene ----------
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(70, innerWidth/innerHeight, 0.1, 1000);
    const renderer = new THREE.WebGLRenderer({ antialias:true });
    renderer.setSize(innerWidth, innerHeight);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    document.body.appendChild(renderer.domElement);

    // Licht
    const hemi = new THREE.HemisphereLight(0xffffff, 0x444444, 0.9);
    scene.add(hemi);
    const dir = new THREE.DirectionalLight(0xffffff, 0.8);
    dir.position.set(5,10,5);
    scene.add(dir);

    // Material für Blöcke (einfach)
    const blockMaterial = new THREE.MeshStandardMaterial({ color: 0x8ec07c, flatShading: true });
    const blockMaterial2 = new THREE.MeshStandardMaterial({ color: 0xc0a070, flatShading: true }); // alternative

    // ---------- Voxel / Level-Generator ----------
    const blockGeo = new THREE.BoxGeometry(1,1,1);
    const blocks = []; // alle Block-Meshes (für Kollisionsabfrage)
    const blockPositions = new Set();

    function addBlock(x,y,z, mat = blockMaterial){
      const mesh = new THREE.Mesh(blockGeo, mat);
      mesh.position.set(x+0.5, y+0.5, z+0.5); // zentriert
      scene.add(mesh);
      blocks.push(mesh);
      blockPositions.add(`${x},${y},${z}`);
      return mesh;
    }

    // Erzeuge Parkour: Folge von Plattformen mit Lücken & Höhen
    function generateParkour(length = 40){
      let x = 0;
      let y = 0;
      for(let i=0;i<length;i++){
        // gelegentlich eine Lücke
        const gap = Math.random() < 0.2 ? 1 : 0;
        x += gap;
        // platform width
        const width = Math.floor(Math.random()*3) + 1; // 1..3
        for(let w=0; w<width; w++){
          addBlock(x + w, y, 0, (Math.random()<0.15)?blockMaterial2:blockMaterial);
        }
        // move forward
        x += width + (Math.random()<0.05 ? 2 : 1);
        // manchmal höhe ändern
        if(Math.random() < 0.25) {
          y += Math.random() < 0.5 ? 1 : -1;
          if(y < 0) y = 0;
        }
      }
      // Start platform (wichtig)
      for(let sx=-2; sx<=2; sx++) addBlock(sx,0,0, blockMaterial2);
      // End platform marker
      for(let ex= x; ex < x+4; ex++) addBlock(ex, y+2, 0, new THREE.MeshStandardMaterial({ color:0xffdd55 }));
    }

    generateParkour(80);

    // Boden (unter die Welt)
    for(let bx=-50; bx<300; bx++){
      addBlock(bx, -5, 0, new THREE.MeshStandardMaterial({ color:0x222222 }));
    }

    // ---------- Spieler (ein AABB-Box) ----------
    const player = {
      pos: new THREE.Vector3(0, 2.5, 0),
      size: new THREE.Vector3(0.6, 1.8, 0.6),
      vel: new THREE.Vector3(0,0,0),
      onGround: false
    };

    // unsichtbarer Player-Mesh nur für Debug (kann entfernt werden)
    const pGeo = new THREE.BoxGeometry(player.size.x, player.size.y, player.size.z);
    const pMat = new THREE.MeshBasicMaterial({ color: 0x3366ff });
    const pMesh = new THREE.Mesh(pGeo, pMat);
    pMesh.visible = false; // sichtbar machen beim debuggen
    scene.add(pMesh);

    // Kamera-Offset
    const camOffset = new THREE.Vector3(0, 2.0, 6);

    // ---------- Input ----------
    const keys = { left:false, right:false, forward:false, back:false, jump:false };

    window.addEventListener('keydown', (e) => {
      if(e.code === 'KeyA') keys.left = true;
      if(e.code === 'KeyD') keys.right = true;
      if(e.code === 'KeyW') keys.forward = true;
      if(e.code === 'KeyS') keys.back = true;
      if(e.code === 'Space') keys.jump = true;
    });
    window.addEventListener('keyup', (e) => {
      if(e.code === 'KeyA') keys.left = false;
      if(e.code === 'KeyD') keys.right = false;
      if(e.code === 'KeyW') keys.forward = false;
      if(e.code === 'KeyS') keys.back = false;
      if(e.code === 'Space') keys.jump = false;
    });

    // Touch controls (Buttons)
    const touchLeft = document.getElementById('touchLeft');
    const touchRight = document.getElementById('touchRight');
    const touchJump = document.getElementById('touchJump');
    function bindTouch(el, key){
      el.addEventListener('touchstart', (e)=>{ e.preventDefault(); keys[key] = true; }, {passive:false});
      el.addEventListener('touchend', (e)=>{ e.preventDefault(); keys[key] = false; }, {passive:false});
      el.addEventListener('touchcancel', (e)=>{ e.preventDefault(); keys[key] = false; }, {passive:false});
    }
    bindTouch(touchLeft, 'left');
    bindTouch(touchRight, 'right');
    bindTouch(touchJump, 'jump');

    // ---------- Kollisions-Hilfsfunktionen ----------
    // Überprüft, ob Box (pos,size) mit irgendeinem Block kollidiert.
    // Return: { collided: true/false, normal: Vector3, penetration: Vector3 }
    function checkCollisionBox(pos, size){
      // Wir prüfen relevante Blöcke in Box-Bereich (integer coords)
      const minX = Math.floor(pos.x - size.x/2 - 1);
      const maxX = Math.floor(pos.x + size.x/2 + 1);
      const minY = Math.floor(pos.y - size.y/2 - 1);
      const maxY = Math.floor(pos.y + size.y/2 + 1);
      const minZ = Math.floor(pos.z - size.z/2 - 1);
      const maxZ = Math.floor(pos.z + size.z/2 + 1);

      for(let x=minX; x<=maxX; x++){
        for(let y=minY; y<=maxY; y++){
          for(let z=minZ; z<=maxZ; z++){
            if(blockPositions.has(`${x},${y},${z}`)){
              // AABB collision test between player box and block at (x,y,z)
              const bx = x + 0.5, by = y + 0.5, bz = z + 0.5;
              const bsize = {x:1, y:1, z:1};
              // compute overlap
              const dx = Math.abs(pos.x - bx) - (size.x/2 + bsize.x/2);
              const dy = Math.abs(pos.y - by) - (size.y/2 + bsize.y/2);
              const dz = Math.abs(pos.z - bz) - (size.z/2 + bsize.z/2);
              if(dx < 0 && dy < 0 && dz < 0){
                // collision - compute smallest penetration axis
                let penetration = new THREE.Vector3();
                let normal = new THREE.Vector3();
                if(dx > dy && dx > dz){
                  // x axis smallest (note dx is negative)
                  penetration.x = -dx;
                  normal.x = (pos.x > bx) ? 1 : -1;
                } else if(dy > dx && dy > dz){
                  penetration.y = -dy;
                  normal.y = (pos.y > by) ? 1 : -1;
                } else {
                  penetration.z = -dz;
                  normal.z = (pos.z > bz) ? 1 : -1;
                }
                return { collided: true, normal, penetration };
              }
            }
          }
        }
      }
      return { collided: false };
    }

    // ---------- Game Loop / Physik ----------
    const GRAVITY = -30; // units per second^2 (hoch -> schneller Fall)
    const MOVE_SPEED = 6.0; // units per second
    const JUMP_SPEED = 10.0;
    let lastTime = performance.now()/1000;

    function step(){
      const now = performance.now()/1000;
      const dt = Math.min(0.05, now - lastTime);
      lastTime = now;

      // Input -> desired horizontal velocity
      let moveX = 0, moveZ = 0;
      if(keys.left) moveX -= 1;
      if(keys.right) moveX += 1;
      if(keys.forward) moveZ -= 1;
      if(keys.back) moveZ += 1;
      // normalize
      let len = Math.hypot(moveX, moveZ);
      if(len > 0){ moveX /= len; moveZ /= len; }

      // apply horizontal velocity (world X/Z)
      player.vel.x = moveX * MOVE_SPEED;
      player.vel.z = moveZ * MOVE_SPEED;

      // gravity
      player.vel.y += GRAVITY * dt;

      // jump request
      if(keys.jump && player.onGround){
        player.vel.y = JUMP_SPEED;
        player.onGround = false;
      }

      // integrate position
      const newPos = player.pos.clone().addScaledVector(player.vel, dt);

      // collision test - do axis by axis for stability
      // X axis
      let tryPos = player.pos.clone();
      tryPos.x = newPos.x;
      let col = checkCollisionBox(tryPos, player.size);
      if(col.collided){
        // push back along normal
        if(col.normal.x !== 0) tryPos.x += col.normal.x * col.penetration.x;
        player.vel.x = 0;
      }
      // Y axis
      tryPos = tryPos.clone();
      tryPos.y = newPos.y;
      col = checkCollisionBox(tryPos, player.size);
      if(col.collided){
        if(col.normal.y !== 0){
          tryPos.y += col.normal.y * col.penetration.y;
          if(col.normal.y > 0){
            // hit ceiling
            player.vel.y = Math.min(player.vel.y, 0);
          } else {
            // landed on ground
            player.onGround = true;
            player.vel.y = 0;
          }
        }
      } else {
        player.onGround = false;
      }
      // Z axis
      tryPos = tryPos.clone();
      tryPos.z = newPos.z;
      col = checkCollisionBox(tryPos, player.size);
      if(col.collided){
        if(col.normal.z !== 0) tryPos.z += col.normal.z * col.penetration.z;
        player.vel.z = 0;
      }
      // commit position
      player.pos.copy(tryPos);

      // update mesh
      pMesh.position.copy(player.pos);

      // camera follows smoothly
      const targetCamPos = new THREE.Vector3(player.pos.x + camOffset.x, player.pos.y + camOffset.y, player.pos.z + camOffset.z);
      camera.position.lerp(targetCamPos, 0.12);
      camera.lookAt(player.pos.x, player.pos.y + 1.0, player.pos.z);
    }

    function animate(){
      requestAnimationFrame(animate);
      step();
      renderer.render(scene, camera);
    }

    // initial camera pos
    camera.position.set(0,3,8);
    animate();

    // ---------- Resize ----------
    window.addEventListener('resize', ()=>{
      camera.aspect = innerWidth/innerHeight;
      camera.updateProjectionMatrix();
      renderer.setSize(innerWidth, innerHeight);
    });

    // ---------- Helper: Respawn if fall out ----------
    setInterval(()=>{
      if(player.pos.y < -20){
        // respawn at start
        player.pos.set(0, 4, 0);
        player.vel.set(0,0,0);
      }
    }, 1000);

    // Optional: show player mesh for debugging
    // pMesh.visible = true;
  </script>
</body>
</html>
