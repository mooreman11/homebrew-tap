class ApplegpuRuntime < Formula
  desc "Metal GPU runtime for Apple Silicon — run GPU workloads in Linux containers"
  homepage "https://github.com/mooreman11/applegpu-runtime"
  version "0.8.0"
  license "Apache-2.0"

  depends_on :macos
  depends_on arch: :arm64

  resource "gpu-container" do
    url "https://github.com/mooreman11/applegpu-runtime/releases/download/v0.8.0/gpu-container"
    sha256 "ebfb62c7c97089630b944475e0ad5b8a43e9be115e3e59499f6eb4081c885786"
  end

  resource "gpu-service" do
    url "https://github.com/mooreman11/applegpu-runtime/releases/download/v0.8.0/gpu-service"
    sha256 "191d68d3ab92ff7a6bfa55806c6fa5686d213e18e0da444f0ea3ae76e051291e"
  end

  def install
    resource("gpu-container").stage do
      bin.install "gpu-container"
    end
    resource("gpu-service").stage do
      bin.install "gpu-service"
    end
  end

  def caveats
    <<~EOS
      To use the Python library:
        pip install applegpu-runtime

      Quick start:
        gpu-service &                    # Start the GPU service
        gpu-container run python:3.11-slim -- python3 -c "
          import applegpu_runtime as gpu
          gpu.init_backend()
          print((gpu.tensor([1,2,3], shape=[3]) + gpu.tensor([4,5,6], shape=[3])).to_list())
        "

      Docker GPU access (no gpu-container needed):
        docker run -v ~/.applegpu/runtime.sock:/var/run/applegpu.sock \\
          -e APPLEGPU_SOCKET=/var/run/applegpu.sock \\
          python:3.11-slim python3 -c "import applegpu_runtime as gpu; ..."
    EOS
  end

  test do
    assert_match "0.8.0", shell_output("#{bin}/gpu-service --version")
    assert_match "0.8.0", shell_output("#{bin}/gpu-container --version")
  end
end
