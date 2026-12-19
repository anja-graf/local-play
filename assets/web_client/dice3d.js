
const facePips = {
  1: [5],
  2: [1, 9],
  3: [1, 5, 9],
  4: [1, 2, 6, 9],
  5: [1, 2, 5, 6, 9],
  6: [1, 2, 3, 4, 6, 9],
};

const finalRotations = {
  1: [90, 0],
  2: [0, 0],
  3: [-90, 90],
  4: [90, -90],
  5: [180, 0],
  6: [-90, 0],
};

function createFace(value, position) {
  const face = document.createElement('div');
  face.className = `dice-face dice-face-${position}`;

  for (const pipPosition of facePips[value]) {
    const pip = document.createElement('span');
    pip.className = `dice-pip pip-${pipPosition}`;
    face.append(pip);
  }

  return face;
}

export function createDice3D(value = 1) {
  const stage = document.createElement('div');
  stage.className = 'dice-stage';

  const cube = document.createElement('div');
  cube.className = 'dice-cube';

  const faces = [
    ['front', 1],
    ['back', 6],
    ['right', 3],
    ['left', 4],
    ['top', 2],
    ['bottom', 5],
  ];

  for (const [position, number] of faces) {
    cube.append(createFace(number, position));
  }

  const [finalX, finalY] = finalRotations[value] ?? finalRotations[1];

  cube.style.setProperty('--final-x', `${finalX}deg`);
  cube.style.setProperty('--final-y', `${finalY}deg`);

  stage.append(cube);

  return stage;
}

export function rollDice3D(stage, value) {
  const cube = stage.querySelector('.dice-cube');
  if (!cube) return;

  const [finalX, finalY] = finalRotations[value] ?? finalRotations[1];

  cube.style.setProperty('--final-x', `${finalX}deg`);
  cube.style.setProperty('--final-y', `${finalY}deg`);

  cube.classList.remove('dice-tumbling');

  void cube.offsetWidth;

  cube.classList.add('dice-tumbling');
}
