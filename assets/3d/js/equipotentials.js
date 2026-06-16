window.equipotentialPoints = [];
let equipotentialMesh;

function createEquipotentials() {

    const geometry = new THREE.BufferGeometry();
    const positions = [];

    const step = 0.8;

    for (let x = -6; x <= 6; x += step) {
        for (let y = -3; y <= 3; y += step) {
            for (let z = -6; z <= 6; z += step) {

                const V = fieldPotentialAt(x, y, z);

                // 🔥 niveles equipotenciales
                const threshold = Math.abs(V) % 2;

                if (threshold < 0.15) {
                    positions.push(x, y, z);
                }
            }
        }
    }

    geometry.setAttribute(
        'position',
        new THREE.Float32BufferAttribute(positions, 3)
    );

    const material = new THREE.PointsMaterial({
        color: 0xffcc00,
        size: 0.06,
        transparent: true,
        opacity: 0.8
    });

    equipotentialMesh = new THREE.Points(geometry, material);
    scene.add(equipotentialMesh);
}