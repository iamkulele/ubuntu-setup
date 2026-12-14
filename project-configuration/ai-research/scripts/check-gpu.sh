import torch
print("PyTorch:", torch.__version__)
print("CUDA available:", torch.cuda.is_available())
if not torch.cuda.is_available():
    raise SystemExit("CUDA is not available")
print("CUDA runtime:", torch.version.cuda)
print("GPU count:", torch.cuda.device_count())
for i in range(torch.cuda.device_count()):
    print(f"GPU {i}: {torch.cuda.get_device_name(i)}")
    props = torch.cuda.get_device_properties(i)
    print(f"  VRAM: {props.total_memory / 1024**3:.2f} GB")
    # Real computation 
    testdevice = torch.device("cuda:0")
    a = torch.randn(4096, 4096, device=device)
    b = torch.randn(4096, 4096, device=device)
    c = a @ btorch.cuda.synchronize()
    print("Matrix multiplication:", c.shape)
    print("Mean:", c.mean().item())
    print("GPU test passed!")
