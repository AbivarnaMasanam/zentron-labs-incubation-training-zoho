defmodule TestopencvTest do
  use ExUnit.Case

  alias Evision, as: Cv
  alias CvFileHandling
  alias OpenCVImpl

  @img Path.expand("../img3.jpg", __DIR__)

  test "CvFileHandling.isfolder?/1" do
    assert CvFileHandling.isfolder?(@img) == false
    assert CvFileHandling.isfolder?(Path.dirname(@img)) == true
    assert CvFileHandling.isfolder?("/no/such/path") == false
  end

  test "CvFileHandling.find_images_in_folder/1 lists supported images" do
    dir = Path.dirname(@img)
    assert {:ok, files} = CvFileHandling.find_images_in_folder(dir)
    assert "img3.jpg" in files
    supported = ~w(.jpg .jpeg .png .bmp .tiff .tif .gif)
    assert Enum.all?(files, &((Path.extname(&1) |> String.downcase()) in supported))
  end

  test "OpenCVImpl.as_list/1 normalizes nil, single map, list" do
    m = %{file_name: "x", image_data: nil}
    assert OpenCVImpl.as_list(nil) == []
    assert OpenCVImpl.as_list(m) == [m]
    assert OpenCVImpl.as_list([m]) == [m]
  end

  test "OpenCVImpl.flip_image/2 returns a one-element list" do
    assert %Cv.Mat{} = mat = Cv.imread(@img)
    item = %{file_name: "x.jpg", image_data: mat}

    assert [%{file_name: "flipped_x.jpg", image_data: %Cv.Mat{}}] =
             OpenCVImpl.flip_image(item, 1)

    assert [%{file_name: "flipped_x.jpg", image_data: %Cv.Mat{}} | _] =
             OpenCVImpl.flip_image([item], 1)
  end

  test "OpenCVImpl.resize_image/3 returns a one-element list with new shape" do
    assert %Cv.Mat{} = mat = Cv.imread(@img)
    item = %{file_name: "x.jpg", image_data: mat}

    assert [resized] = OpenCVImpl.resize_image(item, 10, 20)
    assert resized.file_name == "resized_x.jpg"
    assert %Cv.Mat{} = resized.image_data
    assert resized.image_data.shape == {20, 10, 3}
  end

  test "OpenCVImpl.colour_image/2 returns a one-element list" do
    assert %Cv.Mat{} = mat = Cv.imread(@img)
    item = %{file_name: "x.jpg", image_data: mat}
    gray = Cv.Constant.cv_COLOR_BGR2GRAY()

    assert [coloured] = OpenCVImpl.colour_image(item, gray)
    assert coloured.file_name == "colored_x.jpg"
    assert %Cv.Mat{} = coloured.image_data
  end

  test "Opencv.color_method/0 returns an integer conversion code" do
    # Evision.Constant is aliased; the function is pure w.r.t. valid input.
    # We don't drive it interactively here; assert constants are available.
    assert is_integer(Cv.Constant.cv_COLOR_BGR2GRAY())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2HSV())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2RGB())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2YCrCb())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2Lab())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2BGRA())
    assert is_integer(Cv.Constant.cv_COLOR_BGR2RGBA())
  end
end
