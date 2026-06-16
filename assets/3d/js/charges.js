window.charges = [];
window.chargeMap = {};
function randomPosition() {
    return {
        x: (Math.random() - 0.5) * 6,
        y: 0.5,
        z: (Math.random() - 0.5) * 6
    };
}

function addCharge(value) {

    const id = Date.now().toString();

    const mesh = new THREE.Mesh(
        new THREE.SphereGeometry(0.5, 32, 32),
        new THREE.MeshPhongMaterial({
            color: value > 0 ? 0xff3333 : 0x3366ff
        })
    );

    mesh.position.set(
        (Math.random() - 0.5) * 4,
        0,
        (Math.random() - 0.5) * 4
    );

    mesh.userData.id = id;
    mesh.userData.value = value;

    scene.add(mesh);

    window.charges.push(mesh);
    window.chargeMap[id] = { id, value, mesh };

    window.createLabel(mesh, value);

    updateVectorField();
}
function updateCharge(id, value) {

    const charge = window.chargeMap[id];

    if (!charge) return;

    charge.value = value;
    charge.mesh.userData.value = value;

    charge.mesh.material.color.set(
        value > 0 ? 0xff3333 : 0x3366ff
    );

    updateLabel(charge.mesh, value);

    updateVectorField();
}
function removeCharge(id) {

    const charge = window.chargeMap[id];
    if (!charge) return;

    scene.remove(charge.mesh);

    // remove del array de meshes
    window.charges = window.charges.filter(
        m => m.userData.id !== id
    );

    delete window.chargeMap[id];

    updateVectorField();
}
function moveCharge(id, x, y, z) {

    const charge = window.chargeMap[id];
    if (!charge) return;

    charge.mesh.position.set(x, y, z);

    updateVectorField();
}
window.addCharge = addCharge;
window.updateCharge = updateCharge;
window.removeCharge = removeCharge;
window.moveCharge = moveCharge;