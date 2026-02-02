import { describe, expect, it } from "vitest";
import { cn } from "./utils";

describe("cn utility", () => {
	it("should merge class names", () => {
		expect(cn("foo", "bar")).toBe("foo bar");
	});

	it("should handle conditional classes", () => {
		expect(cn("foo", false && "bar", "baz")).toBe("foo baz");
	});

	it("should merge Tailwind classes correctly", () => {
		// twMerge should deduplicate conflicting Tailwind classes
		expect(cn("px-2 py-1", "px-4")).toBe("py-1 px-4");
	});

	it("should handle arrays of classes", () => {
		expect(cn(["foo", "bar"], "baz")).toBe("foo bar baz");
	});

	it("should handle objects with boolean values", () => {
		expect(cn({ foo: true, bar: false, baz: true })).toBe("foo baz");
	});

	it("should handle undefined and null values", () => {
		expect(cn("foo", undefined, "bar", null, "baz")).toBe("foo bar baz");
	});

	it("should handle empty input", () => {
		expect(cn()).toBe("");
	});

	it("should handle complex Tailwind conflicts", () => {
		// Demonstrate Tailwind-specific merging
		expect(cn("text-red-500 hover:text-blue-500", "text-green-500")).toBe(
			"hover:text-blue-500 text-green-500",
		);
	});
});
