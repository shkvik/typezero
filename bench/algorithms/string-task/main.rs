pub struct Solution;

impl Solution {
    pub fn process_string(text: String) -> String {
        let mut result = String::new();

        for letter in text.to_lowercase().chars() {
            if !"aoyeui".contains(letter) {
                result.push('.');
                result.push(letter);
            }
        }

        result
    }
}
