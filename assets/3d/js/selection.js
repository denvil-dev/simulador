const raycaster = new THREE.Raycaster();
const mouse = new THREE.Vector2();

function initSelection() {

    renderer.domElement.addEventListener("click", (event) => {

        mouse.x = (event.clientX / window.innerWidth) * 2 - 1;
        mouse.y = -(event.clientY / window.innerHeight) * 2 + 1;

        raycaster.setFromCamera(mouse, camera);

        const intersects = raycaster.intersectObjects(window.charges);

        if (intersects.length === 0) return;

        const object = intersects[0].object;

        const id = object.userData.id;

        SelectionChannel.postMessage(id);
    });
}

window.initSelection = initSelection;