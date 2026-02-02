import type { LucideIcon } from "lucide-react";
import type { ROUTES } from "./routes";

export interface NavigationItem {
	title: string;
	path: (typeof ROUTES)[keyof typeof ROUTES];
	icon: LucideIcon;
	description?: string;
}

export const NAVIGATION_ITEMS: readonly NavigationItem[] =
	[] as const satisfies readonly NavigationItem[];
