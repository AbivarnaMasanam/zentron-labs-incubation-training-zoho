defmodule Testopencv do
  def show_image() do
    input =
      IO.gets("""
      Enter the path:
      """)
      |> String.trim()

    # Read the image from the specified path
    mat = read_imageImpl(input)

    case mat do
      %Evision.Mat{} ->
        # Display the image
        Evision.HighGui.imshow("Image", mat)

        # Wait for a key press (0 = wait indefinitely)
        Evision.HighGui.waitKey(0)

        # Close all windows
        Evision.HighGui.destroyAllWindows()

      {:error, reason} ->
        IO.puts("Failed to read image: #{inspect(reason)}")
    end
  end

  defp read_imageImpl(path, flag \\ Evision.Constant.cv_IMREAD_COLOR()) do
    case Evision.imread(path, flags: flag) do
      %Evision.Mat{} = mat -> mat
      {:error, reason} -> {:error, reason}
    end
  end
end
