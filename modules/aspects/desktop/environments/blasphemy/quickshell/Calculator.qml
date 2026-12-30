pragma Singleton

import Quickshell
import QtQuick

Singleton {
    // The answer as text, or "" if this isn't a finished sum
    function evaluate(text: string): string {
        // Allows thousands separators, as in 1,000
        const plain = text.replace(/(\d),(?=\d{3}(?!\d))/g, "$1");
        const compact = plain.replace(/\s+/g, "");
        const tokens = plain.match(/\d+\.?\d*|\.\d+|[-+*\/^%()]/g) ?? [];
        if (tokens.join("") !== compact || !/\d.*[-+*\/^%]/.test(compact)) return "";

        let next = 0;
        const take = symbol => tokens[next] === symbol && ++next > 0;

        function sum() {
            let value = product();
            while (true) {
                if (take("+")) value += product();
                else if (take("-")) value -= product();
                else return value;
            }
        }
        function product() {
            let value = signed();
            while (true) {
                if (take("*")) value *= signed();
                else if (take("/")) value /= signed();
                else return value;
            }
        }
        function signed() {
            return take("-") ? -signed() : power();
        }
        function power() {
            let value = single();
            // A percentage, so 200 * 15% is 30
            while (take("%")) value /= 100;
            return take("^") ? Math.pow(value, signed()) : value;
        }
        function single() {
            if (take("(")) {
                const value = sum();
                return take(")") ? value : NaN;
            }
            return parseFloat(tokens[next++]);
        }

        const answer = sum();
        if (next !== tokens.length || !isFinite(answer)) return "";
        // Hides rounding noise, such as 0.1 + 0.2 giving 0.30000000000000004
        return String(Number(answer.toPrecision(12)));
    }
}
