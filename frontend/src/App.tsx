import { BrowserRouter, Route, Routes } from "react-router-dom";
import { AppLayout } from "@/components/AppLayout";
import { ROUTES } from "@/constants/routes";

export function App() {
	return (
		<BrowserRouter>
			<Routes>
				<Route element={<AppLayout />}>
					<Route path={ROUTES.HOME} element={<div>Hello, World</div>} />
				</Route>
			</Routes>
		</BrowserRouter>
	);
}

export default App;
