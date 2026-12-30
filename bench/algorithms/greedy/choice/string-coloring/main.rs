pub struct Solution;

impl Solution {
    pub fn color_string(text: String) -> String {
        let mut colors = String::new();
        let mut last_first = 'a';
        let mut last_second = 'a';

        for letter in text.chars() {
            if letter >= last_first {
                last_first = letter;
                colors.push('0');
            } else if letter >= last_second {
                last_second = letter;
                colors.push('1');
            } else {
                return String::new();
            }
        }

        colors
    }
}
