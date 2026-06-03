//---------------------------------------------------------------------------------------
// Random appearance pools for AppearanceFromIni (nmHead=RandomHeads, etc.).
// Lists live in Config/XComResources.ini under [LewdCom.AppearanceResourcePools].
//---------------------------------------------------------------------------------------

class AppearanceResourcePools extends Object
	config(Resources);

var config array<name> HEADS;
var config array<name> HAIRS;
var config array<name> BEARDS;

static function array<name> GetPool(name PoolKey)
{
	local array<name> Empty;

	if (PoolKey == 'RandomHeads')
		return default.HEADS;
	if (PoolKey == 'RandomHairs')
		return default.HAIRS;
	if (PoolKey == 'RandomBeards')
		return default.BEARDS;

	return Empty;
}

static function bool IsRandomPoolKey(name Key)
{
	return Key == 'RandomHeads' || Key == 'RandomHairs' || Key == 'RandomBeards';
}

static function name PickRandomFromPool(name PoolKey)
{
	local array<name> Pool;
	local int idx;

	Pool = GetPool(PoolKey);
	if (Pool.Length == 0)
		return '';
	idx = Rand(Pool.Length);
	return Pool[idx];
}
