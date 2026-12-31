import { Table, readPair } from "../../../shared/shared.js";

const [count, humps] = readPair();

function main() {
  let up = new Table(5, humps + 2, 0);
  let down = new Table(5, humps + 2, 0);

  for (let first = 1; first < 5; first++) {
    for (let second = first + 1; second < 5; second++) {
      up.add(second, 1, 1);
    }
  }

  for (let place = 3; place <= count; place++) {
    const nextUp = new Table(5, humps + 2, 0);
    const nextDown = new Table(5, humps + 2, 0);

    for (let before = 1; before < 5; before++) {
      for (let height = 1; height < 5; height++) {
        for (let hump = 1; hump <= humps; hump++) {
          if (height > before) {
            nextUp.add(height, hump, up.get(before, hump));
            nextUp.add(height, hump + 1, down.get(before, hump));
          } else if (height < before) {
            nextDown.add(
              height,
              hump,
              up.get(before, hump) + down.get(before, hump),
            );
          }
        }
      }
    }

    up = nextUp;
    down = nextDown;
  }

  let camels = 0;

  for (let height = 1; height < 5; height++) {
    camels += down.get(height, humps);
  }

  console.log(camels);
}

main();
