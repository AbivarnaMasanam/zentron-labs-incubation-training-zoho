defmodule OpenCVImpl do
  alias Evision, as: Cv

  # ------------------------------------------------------------------
  # Reading
  # ------------------------------------------------------------------

  def read_image() do
    path = IO.gets("Enter the image path: ") |> String.trim()

    if CvFileHandling.isfolder?(path) do
      IO.puts("The provided path is a folder. Finding images!")

      with {:ok, image_files} <- CvFileHandling.find_images_in_folder(path) do
        image_read_data =
          image_files
          |> Enum.map(fn file ->
            full_path = Path.join(path, file)
            {file, read_image_impl(full_path)}
          end)
          |> Enum.flat_map(fn
            {file, %Cv.Mat{} = mat} ->
              [%{file_name: file, image_data: mat}]

            {file, {:error, reason}} ->
              IO.puts("Skipping #{file}: #{inspect(reason)}")
              []
          end)

        if image_read_data == [] do
          {:error, :no_images_found}
        else
          {:ok, image_read_data}
        end
      end
    else
      case read_image_impl(path) do
        %Cv.Mat{} = mat ->
          IO.puts("Image read successfully: #{Path.basename(path) |> String.downcase()}")
          # Always a list — keeps the shape identical for single files and folders.
          {:ok, [%{file_name: Path.basename(path), image_data: mat}]}

        {:error, reason} ->
          {:error, reason}
      end
    end
  end

  defp read_image_impl(path, flag \\ Cv.Constant.cv_IMREAD_COLOR()) do
    case Cv.imread(path, flags: flag) do
      %Cv.Mat{} = mat -> mat
      {:error, reason} -> {:error, reason}
    end
  end

  # ------------------------------------------------------------------
  # Show / write
  # ------------------------------------------------------------------

  def show_images(images) do
    images
    |> as_list()
    |> Enum.each(fn %{file_name: name, image_data: mat} ->
      Evision.HighGui.imshow(name, mat)
    end)

    IO.puts("Press any key to close all image windows...")
    Evision.HighGui.waitKey(0)
    Evision.HighGui.destroyAllWindows()
    IO.puts("All images closed!")
  end

  def write_images(images) do
    images
    |> as_list()
    |> Enum.each(fn %{file_name: name, image_data: mat} ->
      output_path = "output_#{name}"

      case Cv.imwrite(output_path, mat) do
        true -> IO.puts("Image written successfully to #{output_path}")
        false -> IO.puts("Failed to write image #{name}")
      end
    end)
  end

  # ------------------------------------------------------------------
  # Flip
  # ------------------------------------------------------------------

  @doc """
  Prompts the user for a flip code and validates it.
  Codes:  0 = vertical,  1 = horizontal,  -1 = both
  """
  def ask_flip_code() do
    prompt = "Enter flip code (0 for vertical, 1 for horizontal, -1 for both): "

    case Integer.parse(IO.gets(prompt) |> String.trim()) do
      {n, ""} when n in [0, 1, -1] ->
        n

      _ ->
        IO.puts("Invalid flip code. Please enter 0, 1 or -1.")
        ask_flip_code()
    end
  end

  @doc """
  Pure transform: flips every image in `images` using `code`.

  Accepts either a single `%{file_name:, image_data:}` map or a list of them,
  and always returns a list of maps with the `"flipped_"` prefix on the name.
  """
  def flip_image(images, code) when is_integer(code) do
    images
    |> as_list()
    |> Enum.map(fn %{file_name: name, image_data: mat} ->
      flipped_mat = Cv.flip(mat, code)
      %{file_name: "flipped_#{name}", image_data: flipped_mat}
    end)
  end

  @doc """
  Convenience 1-arity version kept for backwards compatibility.
  Prompts for the flip code once, then flips.
  """
  def flip_image(images), do: flip_image(images, ask_flip_code())

  # ------------------------------------------------------------------
  # Resize
  # ------------------------------------------------------------------

  def resize_image(images, width, height) when is_integer(width) and is_integer(height) do
    images
    |> as_list()
    |> Enum.map(fn %{file_name: name, image_data: mat} ->
      resized_mat = Cv.resize(mat, {width, height})
      %{file_name: "resized_#{name}", image_data: resized_mat}
    end)
  end

  # ------------------------------------------------------------------
  # Helpers
  # ------------------------------------------------------------------

  @doc false
  # Normalizes "single map" vs "list of maps" vs nil into a list of maps.
  def as_list(x) when is_list(x), do: x
  def as_list(%{} = m), do: [m]
  def as_list(nil), do: []
end
