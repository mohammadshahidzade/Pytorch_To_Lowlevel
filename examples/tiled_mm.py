"""CPU reference for the four-by-four tile grid in the README."""
import torch

torch.manual_seed(7)
tile = 16
n = 4 * tile
a, b = torch.randn(2, n, n, dtype=torch.float64)
c = torch.zeros_like(a)
blocks = [slice(start, start + tile) for start in range(0, n, tile)]
for i in blocks:
    for j in blocks:
        for k in blocks:
            c[i, j] += a[i, k] @ b[k, j]

reference = a @ b
torch.testing.assert_close(c, reference, rtol=1e-10, atol=1e-10)
print("PASS | max absolute error", (c - reference).abs().max().item())
