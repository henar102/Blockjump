# Blockjump
Sturdy-dollop
<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8">
  <title>BlockJump</title>
  <style>
    body { margin: 0; overflow: hidden; background: #111; }
    canvas { display: block; }
    #info { position: absolute; top: 10px; left: 10px; color: white; font-family: sans-serif; }
  </style>
</head>
<body>
  <div id="info">WASD zum Bewegen, Leertaste zum Springen</div>
  <script type="module">
    import * as THREE from 'https://cdn.skypack.dev/three@0.150.1';
    import { PointerLockControls } from 'https://cdn.skypack.dev/three/examples/jsm/controls/PointerLockControls.js';

    let scene = new THREE.Scene();
    let camera = new THREE.PerspectiveCamera(75, window.innerWidth/window.innerHeight, 0.1, 1000);
    let renderer = new THREE.WebGLRenderer();
    renderer.setSize(window.innerWidth, window.innerHeight);
    document.body.appendChild(renderer.domElement);

    const light = new THREE.DirectionalLight(0xffffff, 1);
    light.position.set(10, 10, 10).normalize();
    scene.add(light);

    const blockGeo = new THREE.BoxGeometry(1, 0.5, 1);
    const blockMat = new THREE.MeshLambertMaterial({ color: 0x00ff00 });

    for (let i = 0; i < 10; i++) {
      let block = new THREE.Mesh(blockGeo, blockMat);
      block.position.set(i * 1.5, 0, 0);
      scene.add(block);
    }

    let player = new THREE.Object3D();
    player.position.set(0, 2, 5);
    scene.add(player);
    camera.position.set(0, 1.6, 0);
    player.add(camera);

    let controls = new PointerLockControls(camera, document.body);
    document.body.addEventListener('click', () => controls.lock());

    let velocity = new THREE.Vector3();
    let direction = new THREE.Vector3();
    let canJump = false;
    let keys = {};

    document.addEventListener('keydown', e => keys[e.code] = true);
    document.addEventListener('keyup', e => keys[e.code] = false);

    function updatePlayer(delta) {
      direction.z = (keys['KeyW'] ? -1 : 0) + (keys['KeyS'] ? 1 : 0);
      direction.x = (keys['KeyA'] ? -1 : 0) + (keys['KeyD'] ? 1 : 0);
      direction.normalize();

      if (keys['Space'] && canJump) {
        velocity.y = 5;
        canJump = false;
      }

      velocity.x -= velocity.x * 10.0 * delta;
      velocity.z -= velocity.z * 10.0 * delta;
      velocity.y -= 9.8 * delta;

      velocity.x += direction.x * 10.0 * delta;
      velocity.z += direction.z * 10.0 * delta;

      player.position.addScaledVector(velocity, delta);

      if (player.position.y < 1) {
        velocity.y = 0;
        player.position.y = 1;
        canJump = true;
      }
    }

    let clock = new THREE.Clock();

    function animate() {
      requestAnimationFrame(animate);
      let delta = clock.getDelta();
      updatePlayer(delta);
      renderer.render(scene, camera);
    }

    animate();
  </script>
</body>
</html>
