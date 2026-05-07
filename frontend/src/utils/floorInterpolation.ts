
interface LinearEquation {
  slope: number;
  intercept: number;
}


function createEquation(
  x1: number,
  y1: number,
  x2: number,
  y2: number
): LinearEquation {
  const slope = (y2 - y1) / (x2 - x1);
  const intercept = y1 - x1 * slope;
  return { slope, intercept };
}


function valueAt(equation: LinearEquation, x: number): number {
  return x * equation.slope + equation.intercept;
}


function getIndexJustAfterX(floorX: number[], searchX: number): number {
  for (let i = 1; i < floorX.length; i++) {
    if (searchX <= floorX[i]) {
      return i;
    }
  }
  return floorX.length - 1;
}


export function getHeightAt(
  floorX: number[],
  floorY: number[],
  xCoord: number
): number {
  if (floorX.length === 0 || floorY.length === 0) {
    return 0;
  }

  if (xCoord <= floorX[0]) {
    return floorY[0];
  }
  if (xCoord >= floorX[floorX.length - 1]) {
    return floorY[floorY.length - 1];
  }

  const index = getIndexJustAfterX(floorX, xCoord);
  const justBeforeX = floorX[index - 1];
  const justBeforeY = floorY[index - 1];
  const justAfterX = floorX[index];
  const justAfterY = floorY[index];

  const equation = createEquation(
    justBeforeX,
    justBeforeY,
    justAfterX,
    justAfterY
  );

  return valueAt(equation, xCoord);
}


export function getSlopeAt(
  floorX: number[],
  floorY: number[],
  xCoord: number
): number {
  if (floorX.length === 0 || floorY.length === 0) {
    return 0;
  }

  const index = getIndexJustAfterX(floorX, xCoord);
  const justBeforeX = floorX[index - 1];
  const justBeforeY = floorY[index - 1];
  const justAfterX = floorX[index];
  const justAfterY = floorY[index];

  const equation = createEquation(
    justBeforeX,
    justBeforeY,
    justAfterX,
    justAfterY
  );

  return equation.slope;
}
