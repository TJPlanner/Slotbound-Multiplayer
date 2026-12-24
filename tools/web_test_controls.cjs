async function canvasPosition(canvas, message) {
  const [, x, y] = message.split(" ").map(Number);
  return canvas.evaluate((element, [x, y]) => ({
    x: x * element.clientWidth / element.width,
    y: y * element.clientHeight / element.height,
  }), [x, y]);
}

async function click(canvas, message, hover = false) {
  const position = await canvasPosition(canvas, message);
  if (hover) {
    await canvas.hover({ position });
    await canvas.page().waitForTimeout(200);
  }
  await canvas.click({ position });
}

module.exports = { canvasPosition, click };
