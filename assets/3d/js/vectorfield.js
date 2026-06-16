let vectorMesh;
const gridPoints = [];
let flowSpeed = 0.02;
let flowRange = 3.0;
let fieldAnimation = 0;
let flowOffset = 0;
function createVectorGrid(){

    for(
        let x=-6;
        x<=6;
        x+=1.5
    ){

        for(
            let y=-2;
            y<=2;
            y+=1.5
        ){

            for(
                let z=-6;
                z<=6;
                z+=1.5
            ){

                gridPoints.push(
                    new THREE.Vector3(
                        x,
                        y,
                        z
                    )
                );

            }
        }
    }
}

function createVectorField(){

    createVectorGrid();

    const geometry =
    new THREE.ConeGeometry(
        0.08,
        0.3,
        6
    );

    geometry.translate(
        0,
        0.15,
        0
    );

    const material =
    new THREE.MeshBasicMaterial({
     
    });

    vectorMesh =
    new THREE.InstancedMesh(
        geometry,
        material,
        gridPoints.length
    );

    scene.add(
        vectorMesh
    );

    updateVectorField();
}
function updateVectorField(){

    if(!vectorMesh){
        return;
    }

    const dummy =
    new THREE.Object3D();

    const up =
    new THREE.Vector3(
        0,
        1,
        0
    );

    let count = 0;

    for(
        const point of gridPoints
    ){

        const field =
        fieldAt(
            point.x,
            point.y,
            point.z
        );
let color = new THREE.Color();

const data = field.userData || {};

const p = data.positiveInfluence || 0;
const n = data.negativeInfluence || 0;

if (p > n) {
    color.set(0xff4444); // rojo (positivo domina)
} 
else if (n > p) {
    color.set(0x4466ff); // azul (negativo domina)
} 
else {
    color.set(0x44ffcc); // neutro
}
        const magnitude =
        field.length();

        if(
            magnitude < 0.001
        ){
            continue;
        }

        const dir =
        field.clone()
        .normalize();

        const animatedPos =
        point.clone()
        .add(
            dir.clone()
          .multiplyScalar(
(
flowOffset +
(point.x + point.z) * 0.1
)
% 4
)
        );

        dummy.position.copy(
            animatedPos
        );

        dummy.quaternion
        .setFromUnitVectors(
            up,
            dir
        );

        const scale =
        Math.min(
            1.5,
            magnitude * 0.002 + 0.5
        );

        dummy.scale.set(
            scale,
            scale,
            scale
        );

        dummy.updateMatrix();
vectorMesh.setColorAt(count, color);
        vectorMesh.setMatrixAt(
            count,
            dummy.matrix
        );

        count++;
    }

    vectorMesh.count =
    count;

    vectorMesh.instanceMatrix.needsUpdate =
    true;
}