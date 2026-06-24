<?php

declare(strict_types=1);

namespace OCA\FreeCADPreview\AppInfo;

use OCA\FreeCADPreview\Preview\FreeCAD;
use OCP\AppFramework\App;
use OCP\AppFramework\Bootstrap\IBootContext;
use OCP\AppFramework\Bootstrap\IBootstrap;
use OCP\AppFramework\Bootstrap\IRegistrationContext;

class Application extends App implements IBootstrap {
	public const APP_ID = 'freecadpreview';

	public function __construct() {
		parent::__construct(self::APP_ID);
	}

	public function register(IRegistrationContext $context): void {
		$context->registerPreviewProvider(FreeCAD::class, '/application\/x-extension-fcstd/');
	}

	public function boot(IBootContext $context): void {
	}
}
