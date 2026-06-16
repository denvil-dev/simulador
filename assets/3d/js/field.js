window.fieldLines = [];

function clearFieldLines(){

    for(const line of fieldLines){
        scene.remove(line);
    }

    fieldLines.length = 0;
}

function fieldAt(x, y, z) {

    let field = new THREE.Vector3(0, 0, 0);

    let positiveInfluence = 0;
    let negativeInfluence = 0;

    for (const charge of window.charges) {

        const dx = x - charge.position.x;
        const dy = y - charge.position.y;
        const dz = z - charge.position.z;

        const r2 = dx*dx + dy*dy + dz*dz + 0.01;

        const strength = charge.userData.value / r2;

        const dir = new THREE.Vector3(dx, dy, dz).normalize();

        const contribution = dir.multiplyScalar(strength);

        field.add(contribution);

        // 🔥 firma de carga
        if (charge.userData.value > 0) {
            positiveInfluence += Math.abs(strength);
        } else {
            negativeInfluence += Math.abs(strength);
        }
    }

    field.userData = {
        positiveInfluence,
        negativeInfluence
    };

    return field;
}
function reachedNegative(point){

    for(const charge of window.charges){

        if(
            charge.userData.value >= 0
        ){
            continue;
        }

        const d =
        point.distanceTo(
            charge.position
        );

        if(d < 0.6){
            return true;
        }
    }

    return false;
}

function createLine(points){

    const geometry =
    new THREE.BufferGeometry()
    .setFromPoints(points);

    const material =
    new THREE.LineBasicMaterial({
        color:0x00ffff
    });

    const line =
    new THREE.Line(
        geometry,
        material
    );

    scene.add(line);

    fieldLines.push(line);
}

function traceFieldLine(
    startPos
){

    const points = [];

    let current =
    startPos.clone();

    for(
        let i=0;
        i<500;
        i++
    ){

        points.push(
            current.clone()
        );

        const field =
        fieldAt(
            current.x,
            current.y,
            current.z
        );

        const magnitude =
        field.length();

        if(
            magnitude < 0.0001
        ){
            break;
        }

        field.normalize();

        current.add(
            field.multiplyScalar(
                0.15
            )
        );

        if(
            current.length() > 20
        ){
            break;
        }

        if(
            reachedNegative(
                current
            )
        ){
            break;
        }
    }

    if(points.length > 2){
        createLine(points);
    }
}

function drawField(){

    clearFieldLines();

    for(
        const charge of window.charges
    ){

        if(
            charge.userData.value <= 0
        ){
            continue;
        }

        for(
            let angle=0;
            angle<360;
            angle+=15
        ){

            const rad =
            angle *
            Math.PI /
            180;

            const start =
            charge.position.clone();

            start.x +=
            Math.cos(rad)*0.7;

            start.z +=
            Math.sin(rad)*0.7;

            traceFieldLine(
                start
            );
        }
    }
}
function fieldPotentialAt(x, y, z) {

    let V = 0;

    for (const charge of window.charges) {

        const dx = x - charge.position.x;
        const dy = y - charge.position.y;
        const dz = z - charge.position.z;

        const r = Math.sqrt(dx*dx + dy*dy + dz*dz);

        if (r < 0.2) continue;

        V += charge.userData.value / r;
    }

    return V;
}
window.drawField =
drawField;