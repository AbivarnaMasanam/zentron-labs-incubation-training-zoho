defmodule Opencv do
  import Evision.Constant

  def run(image_data \\ []) do
    case get_input() do
      {1, _} ->
        case OpenCVImpl.read_image() do
          {:ok, images} ->
            IO.inspect(images, label: "Loaded images")
            # If you loaded a *new* batch, append to existing data instead of
            # replacing — comment the line below if you prefer to replace.
            run(image_data ++ images)

          {:error, reason} ->
            IO.puts("Failed to read image: #{inspect(reason)}")
            run(image_data)
        end

      {2, _} ->
        if image_data == [] do
          IO.puts("No image loaded. Please select option 1 first.")
        else
          OpenCVImpl.show_images(image_data)
        end

        run(image_data)

      {3, _} ->
        if image_data == [] do
          IO.puts("No image loaded. Please select option 1 first.")
        else
          OpenCVImpl.write_images(image_data)
        end

        run(image_data)

      {4, _} ->
        if image_data == [] do
          IO.puts("No image loaded. Please select option 1 to read an image.")
          run(image_data)
        else
          # Prompt for the flip code ONCE, before the one-by-one vs all loop.
          code = OpenCVImpl.ask_flip_code()

          case process_input() do
            1 ->
              # Flip each map individually, unwrap the one-element list with hd/1,
              # and thread the accumulated list back into run/1.
              flipped =
                Enum.map(image_data, fn item ->
                  OpenCVImpl.flip_image(item, code) |> hd()
                end)

              run(flipped)

            2 ->
              run(OpenCVImpl.flip_image(image_data, code))

            _ ->
              IO.puts("Invalid option. Please select 1 or 2.")
              run(image_data)
          end
        end

      {5, _} ->
        if image_data == [] do
          IO.puts("No image loaded. Please select option 1 to read an image.")
          run(image_data)
        else
          case process_input() do
            1 ->
              # Resize each map individually, unwrap the one-element list with hd/1,
              # and thread the accumulated list back into run/1.
              resized =
                Enum.map(image_data, fn item ->
                  {width, height} = resize_input()
                  OpenCVImpl.resize_image(item, width, height) |> hd()
                end)

              run(resized)

            2 ->
              {width, height} = resize_input()
              run(OpenCVImpl.resize_image(image_data, width, height))

            _ ->
              IO.puts("Invalid option. Please select 1 or 2.")
              run(image_data)
          end
        end

      {6, _} ->
        if image_data == [] do
          IO.puts("No image loaded. Please select option 1 to read an image.")
          run(image_data)
        else
          case process_input() do
            1 ->
              # Colour each map individually, unwrap the one-element list with hd/1,
              # and thread the accumulated list back into run/1.
              color = color_method()
              IO.inspect(color)

              coloured =
                Enum.map(image_data, fn item ->
                  OpenCVImpl.colour_image(item |> hd(), color)
                end)

              run(coloured)

            2 ->
              color = color_method()
              IO.inspect(color)
              run(OpenCVImpl.colour_image(image_data, color))

            _ ->
              IO.puts("Invalid option. Please select 1 or 2.")
              run(image_data)
          end
        end

      {0, _} ->
        IO.puts("Exiting the program.")
        System.halt(0)

      _ ->
        IO.puts("Invalid option.")
        run(image_data)
    end
  end

  # ------------------------------------------------------------------
  # Input helpers
  # ------------------------------------------------------------------

  defp get_input() do
    Integer.parse(
      IO.gets("""
      Select the Operations:
      1. Image read
      2. Image Show
      3. Image write
      4. Image flip
      5. Image resize
      6. Image colour
      0. Exit

      Enter the number of the operation you want to perform:
      """)
    )
  end

  defp process_input() do
    prompt = """
    How you want to Process the image?:
    1. One by One
    2. All at once
    0. Exit
    """

    case Integer.parse(IO.gets(prompt) |> String.trim()) do
      {n, _} when n in 0..2 ->
        n

      _ ->
        IO.puts("Invalid option. Please select 0, 1 or 2.")
        process_input()
    end
  end

  defp resize_input() do
    width =
      case Integer.parse(IO.gets("Enter the new width: ") |> String.trim()) do
        {w, _} when w > 0 ->
          w

        _ ->
          IO.puts("Invalid width. Please enter a positive integer.")
          resize_input()
      end

    height =
      case Integer.parse(IO.gets("Enter the new height: ") |> String.trim()) do
        {h, _} when h > 0 ->
          h

        _ ->
          IO.puts("Invalid height. Please enter a positive integer.")
          resize_input()
      end

    {width, height}
  end

  def color_method() do
    prompt = """
    Choose the color conversion code:
    1. BGR2GRAY
    2. BGR2HSV
    3. BGR2RGB
    4. BGR2YCrCb
    5. BGR2Lab
    6. BGR2BGRA
    7. BGR2RGBA
    """

    case IO.gets(prompt) |> String.trim() |> Integer.parse() do
      {code, ""} when code in 1..7 ->
        case code do
          1 -> cv_COLOR_BGR2GRAY()
          2 -> cv_COLOR_BGR2HSV()
          3 -> cv_COLOR_BGR2RGB()
          4 -> cv_COLOR_BGR2YCrCb()
          5 -> cv_COLOR_BGR2Lab()
          6 -> cv_COLOR_BGR2BGRA()
          7 -> cv_COLOR_BGR2RGBA()
        end

      _ ->
        IO.puts("Invalid color conversion code. Please enter a valid code.")
        color_method()
    end
  end
end
