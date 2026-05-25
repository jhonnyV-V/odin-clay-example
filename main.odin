package main

import clay "./clay-odin"
import "core:c"
import "vendor:raylib"

FONT_ID_BODY_16 :: 0
FONT_ID_TITLE_52 :: 1
FONT_ID_TITLE_48 :: 2
FONT_ID_TITLE_36 :: 3
FONT_ID_TITLE_32 :: 4
FONT_ID_BODY_36 :: 5
FONT_ID_BODY_30 :: 6
FONT_ID_BODY_28 :: 7
FONT_ID_BODY_24 :: 8
FONT_ID_TITLE_56 :: 9
WHITE: clay.Color = {255, 255, 255, 255}

RaylibFont :: struct {
	fontId: u16,
	font:   raylib.Font,
}

raylibFonts := [dynamic]RaylibFont{}

Document :: struct {
	title:    string,
	contents: string,
}
selectedDocument := 0

loadFont :: proc(fontId: u16, fontSize: u16, path: cstring) {
	assign_at(
		&raylibFonts,
		fontId,
		RaylibFont {
			font = raylib.LoadFontEx(path, cast(i32)fontSize * 2, nil, 0),
			fontId = cast(u16)fontId,
		},
	)
	raylib.SetTextureFilter(raylibFonts[fontId].font.texture, raylib.TextureFilter.TRILINEAR)
}

errorHandler :: proc "c" (errorData: clay.ErrorData) {
	if (errorData.errorType == clay.ErrorType.DuplicateId) {
		// etc
	}
}

HeaderButton :: proc(text: string) {
	if clay.UI()(
	{
		layout = {padding = {left = 16, right = 16, top = 8, bottom = 8}},
		backgroundColor = {140, 140, 140, 255},
		cornerRadius = {5, 5, 5, 5},
	},
	) {
		clay.Text(
			text,
			clay.TextElementConfig{fontId = FONT_ID_BODY_16, fontSize = 16, textColor = WHITE},
		)
	}
}

RenderDropdownMenuItem :: proc(text: string) {
	if clay.UI()({layout = {padding = {left = 16, right = 16, top = 8, bottom = 8}}}) {
		clay.Text(
			text,
			clay.TextElementConfig{fontId = FONT_ID_BODY_16, fontSize = 16, textColor = WHITE},
		)
	}
}


handleSidebarInteraction :: proc "c" (
	id: clay.ElementId,
	pointerData: clay.PointerData,
	userData: rawptr,
) {
	if pointerData.state == .PressedThisFrame {
		if int(uintptr(userData)) >= 0 && int(uintptr(userData)) < len(documents) {
			selectedDocument = int(uintptr(userData))
		}
	}

}

main :: proc() {
	screenWidth: c.int = 1000
	screenHeight: c.int = 550
	raylib.InitWindow(screenWidth, screenHeight, "clay example - basic window")
	raylib.SetConfigFlags({.VSYNC_HINT, .WINDOW_RESIZABLE, .MSAA_4X_HINT})
	raylib.SetTargetFPS(raylib.GetMonitorRefreshRate(0))

	clayRequiredMemory: c.size_t = c.size_t(clay.MinMemorySize())
	memory := make([^]u8, clayRequiredMemory)
	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(clayRequiredMemory, memory)

	clay.Initialize(
		arena,
		{width = f32(raylib.GetScreenWidth()), height = f32(raylib.GetScreenHeight())},
		{handler = errorHandler},
	)
	clay.SetMeasureTextFunction(MeasureText, nil)

	loadFont(FONT_ID_TITLE_56, 56, "resources/Calistoga-Regular.ttf")
	loadFont(FONT_ID_TITLE_52, 52, "resources/Calistoga-Regular.ttf")
	loadFont(FONT_ID_TITLE_48, 48, "resources/Calistoga-Regular.ttf")
	loadFont(FONT_ID_TITLE_36, 36, "resources/Calistoga-Regular.ttf")
	loadFont(FONT_ID_TITLE_32, 32, "resources/Calistoga-Regular.ttf")
	loadFont(FONT_ID_BODY_36, 36, "resources/Quicksand-Semibold.ttf")
	loadFont(FONT_ID_BODY_30, 30, "resources/Quicksand-Semibold.ttf")
	loadFont(FONT_ID_BODY_28, 28, "resources/Quicksand-Semibold.ttf")
	loadFont(FONT_ID_BODY_24, 24, "resources/Quicksand-Semibold.ttf")
	loadFont(FONT_ID_BODY_16, 16, "resources/Quicksand-Semibold.ttf")


	for !raylib.WindowShouldClose() {
		defer free_all(context.temp_allocator)

		clay.SetLayoutDimensions(
			{height = c.float(raylib.GetRenderHeight()), width = c.float(raylib.GetRenderWidth())},
		)
		clay.SetPointerState(
			transmute(clay.Vector2)raylib.GetMousePosition(),
			raylib.IsMouseButtonDown(raylib.MouseButton.LEFT),
		)
		clay.UpdateScrollContainers(
			false,
			transmute(clay.Vector2)raylib.GetMouseWheelMoveV() * 10,
			raylib.GetFrameTime(),
		)

		sizingExpand := clay.Sizing {
			width  = clay.SizingGrow(),
			height = clay.SizingGrow(),
		}

		segmentColor := clay.Color{90, 90, 90, 255}
		radius := clay.CornerRadius{8, 8, 8, 8}

		clay.BeginLayout()
		delta := raylib.GetFrameTime()

		when ODIN_DEBUG {
			clay.SetDebugModeEnabled(true)
		}

		if clay.UI(clay.ID("OuterContainer"))(
		{
			backgroundColor = {43, 42, 51, 255},
			layout = {
				sizing = sizingExpand,
				layoutDirection = .TopToBottom,
				padding = {left = 16, right = 16, top = 16, bottom = 16},
				childGap = 16,
			},
		},
		) {

			if clay.UI(clay.ID("HeaderBar"))(
			{
				layout = {
					sizing = {height = clay.SizingFixed(60), width = clay.SizingGrow()},
					layoutDirection = .LeftToRight,
					childGap = 16,
					childAlignment = {y = .Center},
					padding = {left = 16, right = 16},
				},
				backgroundColor = segmentColor,
				cornerRadius = radius,
			},
			) {
				fileButtonId := clay.ID("FileButton")
				fileMenuId := clay.ID("FileMenu")
				if clay.UI(fileButtonId)(
				{
					layout = {padding = {left = 16, right = 16, top = 8, bottom = 8}},
					backgroundColor = {140, 140, 140, 255},
					cornerRadius = {5, 5, 5, 5},
				},
				) {
					clay.Text(
						"File",
						clay.TextElementConfig {
							fontId = FONT_ID_BODY_16,
							fontSize = 16,
							textColor = WHITE,
						},
					)

					isFileMenuVisible :=
						clay.PointerOver(fileButtonId) || clay.PointerOver(fileMenuId)
					if isFileMenuVisible {
						if clay.UI(fileMenuId)(
						{
							layout = {
								layoutDirection = .TopToBottom,
								sizing = {width = clay.SizingFixed(200)},
							},
							floating = clay.FloatingElementConfig {
								attachment = clay.FloatingAttachPoints{parent = .LeftBottom},
								attachTo = .Parent,
								zIndex = 100,
								offset = {0, 2},
							},
							backgroundColor = {40, 40, 40, 255},
							cornerRadius = radius,
						},
						) {
							RenderDropdownMenuItem("New")
							RenderDropdownMenuItem("Open")
							RenderDropdownMenuItem("Close")
						}
					}
				}
				HeaderButton("Edit")
				if clay.UI()({layout = {sizing = {width = clay.SizingGrow()}}}) {
				}
				HeaderButton("Upload")
				HeaderButton("Media")
				HeaderButton("Support")
			}
			if clay.UI(clay.ID("LowerContent"))(
			{layout = {sizing = sizingExpand, layoutDirection = .LeftToRight, childGap = 16}},
			) {
				if clay.UI(clay.ID("Sidebar"))(
				{
					layout = {
						sizing = {width = clay.SizingFixed(200), height = clay.SizingGrow()},
						layoutDirection = .TopToBottom,
						childGap = 8,
						padding = {16, 16, 16, 16},
					},
					backgroundColor = segmentColor,
					cornerRadius = radius,
				},
				) {
					for i in 0 ..< len(documents) {
						doc := documents[i]
						if selectedDocument == i {
							if clay.UI()(
							{
								layout = {
									padding = {16, 16, 16, 16},
									sizing = {width = clay.SizingGrow()},
								},
								cornerRadius = radius,
								backgroundColor = {120, 120, 120, 255},
							},
							) {
								clay.Text(
									doc.title,
									clay.TextElementConfig {
										fontSize = 24,
										fontId = FONT_ID_BODY_24,
										textColor = WHITE,
									},
								)
							}
						} else {
							if clay.UI()(
							{
								layout = {
									padding = {16, 16, 16, 16},
									sizing = {width = clay.SizingGrow()},
								},
								cornerRadius = radius,
								backgroundColor = clay.Hovered() ? {120, 120, 120, 120} : {},
							},
							) {
								clay.Text(
									doc.title,
									clay.TextElementConfig {
										fontSize = 24,
										fontId = FONT_ID_BODY_24,
										textColor = WHITE,
									},
								)
								clay.OnHover(handleSidebarInteraction, rawptr(uintptr(i)))
							}
						}
					}
				}
				if clay.UI(clay.ID("MainContent"))(
				{
					layout = {
						sizing = sizingExpand,
						layoutDirection = .TopToBottom,
						childGap = 16,
						padding = {16, 16, 16, 16},
					},
					backgroundColor = segmentColor,
					cornerRadius = radius,
					clip = {
						vertical = true,
						horizontal = true,
						childOffset = clay.GetScrollOffset(),
					},
				},
				) {
					doc := documents[selectedDocument]
					clay.Text(
						doc.title,
						clay.TextElementConfig {
							fontSize = 24,
							fontId = FONT_ID_BODY_24,
							textColor = WHITE,
							wrapMode = .Words,
						},
					)
					clay.Text(
						doc.contents,
						clay.TextElementConfig {
							fontSize = 16,
							fontId = FONT_ID_BODY_16,
							textColor = WHITE,
							wrapMode = .Words,
						},
					)
				}
			}
		}
		renderCommands := clay.EndLayout(delta)


		raylib.BeginDrawing()
		raylib.ClearBackground(raylib.BLACK)
		ClayRaylibRender(&renderCommands)
		raylib.EndDrawing()
	}

	raylib.CloseWindow()
}
