// =========================
// ESCENA
// =========================

const scene = new THREE.Scene();

scene.background =
new THREE.Color(0x0a0a1a);

// =========================
// CAMARA
// =========================

const camera =
new THREE.PerspectiveCamera(
60,
window.innerWidth / window.innerHeight,
0.1,
1000
);

camera.position.set(
8,
6,
8
);

camera.lookAt(0,0,0);

// =========================
// RENDERER
// =========================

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
.appendChild(renderer.domElement);

// =========================
// LUCES
// =========================

const ambient =
new THREE.AmbientLight(
0xffffff,
1
);

scene.add(ambient);

// =========================
// GRID
// =========================

const grid =
new THREE.GridHelper(
20,
20,
0x555555,
0x333333
);

scene.add(grid);

// =========================
// CARGAS
// =========================

const charges = [];

// =========================
// CREAR CARGA
// =========================

function addCharge(
x,
y,
z,
value
){

const mesh =
new THREE.Mesh(
new THREE.SphereGeometry(
0.5,
32,
32
),
new THREE.MeshPhongMaterial({
color:
value > 0
? 0xff3333
: 0x3366ff
})
);

mesh.position.set(
x,
y,
z
);

scene.add(mesh);

charges.push({
mesh,
value,
x,
y,
z
});

return charges.length - 1;
}

// =========================
// ELIMINAR CARGA
// =========================

function removeCharge(index){

if(
index < 0 ||
index >= charges.length
){
return;
}

scene.remove(
charges[index].mesh
);

charges.splice(index,1);
}

// =========================
// ACTUALIZAR CARGA
// =========================

function updateCharge(
index,
newValue
){

if(
index < 0 ||
index >= charges.length
){
return;
}

const charge =
charges[index];

charge.value =
newValue;

charge.mesh.material.color.setHex(
newValue > 0
? 0xff3333
: 0x3366ff
);
}

// =========================
// EXPONER A FLUTTER
// =========================

window.addCharge =
addCharge;

window.removeCharge =
removeCharge;

window.updateCharge =
updateCharge;

// =========================
// DEMO INICIAL
// =========================

addCharge(
-2,
0.5,
0,
500
);

addCharge(
2,
0.5,
0,
-500
);

// =========================
// LOOP
// =========================

function animate(){

requestAnimationFrame(
animate
);

renderer.render(
scene,
camera
);

}

animate();

// =========================
// RESIZE
// =========================

window.addEventListener(
'resize',
() => {

camera.aspect =
window.innerWidth /
window.innerHeight;

camera.updateProjectionMatrix();

renderer.setSize(
window.innerWidth,
window.innerHeight
);

}
);