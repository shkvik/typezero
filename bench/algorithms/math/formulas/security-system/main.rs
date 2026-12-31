use shared::read_ints;

#[derive(Clone, Copy)]
struct Point {
    x: i64,
    y: i64,
}

fn triangle(size: i64) -> i64 {
    if size <= 0 {
        0
    } else {
        size * (size + 1) / 2
    }
}

fn distances(from: i64, to: i64, mark: i64) -> i64 {
    if to <= from {
        0
    } else if from >= mark {
        triangle(to - mark) - triangle(from - mark)
    } else if to <= mark {
        triangle(mark - from - 1) - triangle(mark - to - 1)
    } else {
        triangle(mark - from - 1) + triangle(to - mark)
    }
}

struct Castle {
    size: i64,
    low: Point,
    high: Point,
}

impl Castle {
    fn sensors(&self) -> [Point; 4] {
        let (low, high) = (self.low, self.high);
        [low, high, Point { x: low.x, y: high.y }, Point { x: high.x, y: low.y }]
    }

    fn can_finish(&self, from: Point, left: [i64; 4]) -> bool {
        let needed = self.sensors().map(|sensor| self.spent(from, sensor));

        if (0..3).any(|index| needed[index] > left[index]) {
            return false;
        }

        let width = self.high.x - from.x.max(self.low.x);
        let height = self.high.y - from.y.max(self.low.y);
        let cells = if width > 0 && height > 0 { width * height } else { 0 };
        let flips = cells.min((left[2] - needed[2]) / 2);
        needed[3] - 2 * flips <= left[3]
    }

    fn spent(&self, from: Point, sensor: Point) -> i64 {
        let mut place = from;
        let mut sum = 0;
        let corners = [
            self.low,
            Point { x: self.low.x, y: self.high.y },
            self.high,
            Point { x: self.size, y: self.size },
        ];

        for corner in corners {
            if corner.x > place.x {
                sum += distances(place.x, corner.x, sensor.x)
                    + (corner.x - place.x) * (place.y - sensor.y).abs();
                place.x = corner.x;
            }
            if corner.y > place.y {
                sum += distances(place.y, corner.y, sensor.y)
                    + (corner.y - place.y) * (place.x - sensor.x).abs();
                place.y = corner.y;
            }
        }

        sum
    }
}

fn spend(left: [i64; 4], sensors: [Point; 4], next: Point) -> [i64; 4] {
    std::array::from_fn(|index| {
        let sensor = sensors[index];
        left[index] - (sensor.x - next.x).abs() - (sensor.y - next.y).abs()
    })
}

fn main() {
    let numbers = read_ints();
    let (size, limit, a, b, side) = (numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    let high = Point { x: a + side - 1, y: b + side - 1 };
    let castle = Castle { size, low: Point { x: a, y: b }, high };
    let sensors = castle.sensors();
    let mut place = Point { x: 1, y: 1 };
    let mut left = [limit; 4];

    if !castle.can_finish(place, left) {
        println!("Impossible");

        return;
    }

    let mut steps = String::new();

    while place.x < size || place.y < size {
        let right = Point { x: place.x + 1, y: place.y };
        let spent = spend(left, sensors, right);

        if place.x < size && castle.can_finish(right, spent) {
            place = right;
            left = spent;
            steps.push('R');
        } else {
            place.y += 1;
            left = spend(left, sensors, place);
            steps.push('U');
        }
    }

    println!("{steps}");
}
