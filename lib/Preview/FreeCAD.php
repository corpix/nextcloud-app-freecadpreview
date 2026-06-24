<?php

declare(strict_types=1);

namespace OCA\FreeCADPreview\Preview;

use OCA\FreeCADPreview\AppInfo\Application;
use OCP\Files\File;
use OCP\Files\FileInfo;
use OCP\IImage;
use OCP\Image;
use OCP\ITempManager;
use OCP\Preview\IProviderV2;
use OCP\Server;
use Psr\Log\LoggerInterface;

class FreeCAD implements IProviderV2 {
	private const THUMBNAIL_ENTRY = 'thumbnails/Thumbnail.png';

	public function getMimeType(): string {
		return '/application\/x-extension-fcstd/';
	}

	public function isAvailable(FileInfo $file): bool {
		return $file->getSize() > 0;
	}

	public function getThumbnail(File $file, int $maxX, int $maxY): ?IImage {
		$tmpManager = Server::get(ITempManager::class);
		$logger = Server::get(LoggerInterface::class);

		$tmpPath = $tmpManager->getTemporaryFile();
		if ($tmpPath === false) {
			return null;
		}

		try {
			$source = $file->fopen('r');
			if ($source === false) {
				return null;
			}
			$target = fopen($tmpPath, 'w');
			if ($target === false) {
				fclose($source);
				return null;
			}
			stream_copy_to_stream($source, $target);
			fclose($source);
			fclose($target);

			$zip = new \ZipArchive();
			if ($zip->open($tmpPath) !== true) {
				return null;
			}
			$png = $zip->getFromName(self::THUMBNAIL_ENTRY);
			$zip->close();

			if ($png === false) {
				$logger->debug(
					'FreeCAD file has no embedded thumbnail: ' . $file->getPath(),
					['app' => Application::APP_ID]
				);
				return null;
			}

			$image = new Image();
			$image->loadFromData($png);
			if (!$image->valid()) {
				return null;
			}
			$image->scaleDownToFit($maxX, $maxY);
			return $image;
		} finally {
			$tmpManager->clean();
		}
	}
}
