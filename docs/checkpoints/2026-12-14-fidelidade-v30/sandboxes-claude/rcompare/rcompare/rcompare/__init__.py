"""rcompare — comparação perceptual de renders por região (FLIP, SSIM, IoU de silhueta)."""
from .flip import flip_map, DEFAULT_PPD
from .core import compare_pair, compare_sequence, load_config

__all__ = ["flip_map", "DEFAULT_PPD", "compare_pair", "compare_sequence", "load_config"]
__version__ = "0.1.0"
