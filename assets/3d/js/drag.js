let draggedCharge = null;

const dragPlane =
new THREE.Plane(
new THREE.Vector3(0,1,0),
0
);

const dragRaycaster =
new THREE.Raycaster();

const dragMouse =
new THREE.Vector2();

renderer.domElement.addEventListener(
"pointerdown",
event => {

dragMouse.x =
(event.clientX /
window.innerWidth) * 2 - 1;

dragMouse.y =
-(event.clientY /
window.innerHeight) * 2 + 1;

dragRaycaster.setFromCamera(
dragMouse,
camera
);

const hits =
dragRaycaster.intersectObjects(
window.charges
);

if(hits.length === 0){
return;
}

draggedCharge =
hits[0].object;
}
);

renderer.domElement.addEventListener(
"pointermove",
event => {

if(!draggedCharge){
return;
}

dragMouse.x =
(event.clientX /
window.innerWidth) * 2 - 1;

dragMouse.y =
-(event.clientY /
window.innerHeight) * 2 + 1;

dragRaycaster.setFromCamera(
dragMouse,
camera
);

const point =
new THREE.Vector3();

dragRaycaster.ray.intersectPlane(
dragPlane,
point
);

draggedCharge.position.copy(
point

);
drawField();

}
);

renderer.domElement.addEventListener(
"pointerup",
() => {

draggedCharge = null;

}
);