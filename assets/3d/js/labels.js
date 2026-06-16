function createLabel(mesh, value) {
    const canvas = document.createElement("canvas");
    const ctx = canvas.getContext("2d");

    canvas.width = 256;
    canvas.height = 128;

    ctx.fillStyle = "white";
    ctx.font = "bold 36px Arial";
    ctx.textAlign = "center";
    ctx.fillText(value + " μC", 128, 64);

    const texture = new THREE.CanvasTexture(canvas);

    const sprite = new THREE.Sprite(
        new THREE.SpriteMaterial({
            map: texture,
            transparent: true
        })
    );

    sprite.scale.set(2, 1, 1);
    sprite.position.set(0, 1, 0);

    mesh.add(sprite);
    mesh.userData.label = sprite;
}

function updateLabel(mesh, value) {
    const sprite = mesh.userData.label;
    if (!sprite) return;

    const canvas = sprite.material.map.image;
    const ctx = canvas.getContext("2d");

    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.fillStyle = "white";
    ctx.font = "bold 36px Arial";
    ctx.textAlign = "center";
    ctx.fillText(value + " μC", 128, 64);

    sprite.material.map.needsUpdate = true;
}

window.createLabel = createLabel;
window.updateLabel = updateLabel;