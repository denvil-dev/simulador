const scene = new THREE.Scene();

scene.background =
new THREE.Color(0x0a0a1a);

const camera =
new THREE.PerspectiveCamera(
60,
window.innerWidth/window.innerHeight,
0.1,
1000
);

camera.position.set(
8,
6,
8
);

camera.lookAt(
0,
0,
0
);

const renderer =
new THREE.WebGLRenderer({
antialias:true
});

renderer.setSize(
window.innerWidth,
window.innerHeight
);

document
.getElementById("container")
.appendChild(
renderer.domElement
);

const ambient =
new THREE.AmbientLight(
0xffffff,
1
);

scene.add(ambient);

const grid =
new THREE.GridHelper(
20,
20
);

scene.add(grid);