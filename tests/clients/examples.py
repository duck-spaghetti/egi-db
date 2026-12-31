"""Parse the vault's bound SQL examples on the deployed provider."""
from pathlib import Path
import sys

from fixture import check_target, scalar
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))
from db_inventory.operations import prepare_examples


if __name__ == '__main__':
    check_target()
    statements = list(prepare_examples())
    scalar('\n'.join(statements))
    print('PASS parsed SQL examples', len(statements) // 2)
