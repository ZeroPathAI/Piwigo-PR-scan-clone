<?php
// +-----------------------------------------------------------------------+
// | This file is part of Piwigo.                                          |
// |                                                                       |
// | For copyright and license information, please view the COPYING.txt    |
// | file that was distributed with this source code.                      |
// +-----------------------------------------------------------------------+

if (!defined('PHPWG_ROOT_PATH'))
{
  die('Hacking attempt!');
}

$upgrade_description = 'add login_attempts table to track authentication events';

pwg_query('
CREATE TABLE IF NOT EXISTS `'.LOGIN_ATTEMPTS_TABLE.'` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` mediumint(8) unsigned DEFAULT NULL,
  `username` varchar(255) NOT NULL,
  `outcome` enum(\'success\',\'failure\') NOT NULL,
  `ip_address` varchar(50) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `connected_with` varchar(100) DEFAULT NULL,
  `auth_origin` varchar(100) DEFAULT NULL,
  `remember_me` tinyint(1) DEFAULT 0,
  `failure_reason` varchar(255) DEFAULT NULL,
  `session_idx` varchar(255) DEFAULT NULL,
  `occurred_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_idx` (`user_id`),
  KEY `outcome_idx` (`outcome`),
  KEY `occurred_idx` (`occurred_on`)
) ENGINE=MyISAM
;');

echo "\n".$upgrade_description."\n";

?>
