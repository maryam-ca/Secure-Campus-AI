from app.main import acquire_single_instance


def test_a_second_copy_cannot_start():
    first = acquire_single_instance(port=0)
    port = first.getsockname()[1]
    try:
        assert acquire_single_instance(port=port) is None
    finally:
        first.close()
