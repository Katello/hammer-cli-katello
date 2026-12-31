require File.join(File.dirname(__FILE__), '../test_helper')
require File.join(File.dirname(__FILE__), 'product_helpers')

describe "listing products" do
  include ProductHelpers

  let(:empty_response_table) do
    <<eostring
---|------|-------------|--------------|----------|--------------|-----------
ID | NAME | DESCRIPTION | ORGANIZATION | ORPHANED | REPOSITORIES | SYNC STATE
---|------|-------------|--------------|----------|--------------|-----------
eostring
  end

  it 'displays the table properly' do
    api_expects(:products, :index, 'index products').returns(index_response([]))
    assert_cmd(
      success_result(empty_response_table),
      run_cmd(%w(product list --organization-id 1))
    )
  end

  it 'by organization ID' do
    ex = api_expects(:products, :index, 'index products') do |par|
      par['organization_id'] == 1
    end
    ex.returns(index_response([]))

    assert_equal(
      0,
      run_cmd(%w(product list --organization-id 1)).exit_code
    )
  end

  it 'by organization ID and subscription ID' do
    ex = api_expects(:products, :index, 'organization product list') do |par|
      par['organization_id'] == 1 && par['subscription_id'] == 1
    end
    ex.returns(index_response([]))

    assert_equal(
      0,
      run_cmd(%w(product list --organization-id 1 --subscription-id 1)).exit_code
    )
  end

  it 'by organization ID and sync plan ID' do
    ex = api_expects(:products, :index, 'organization product list') do |par|
      par['organization_id'] == 1 && par['sync_plan_id'] == 1
    end
    ex.returns(index_response([]))

    assert_equal(
      0,
      run_cmd(%w(product list --organization-id 1 --sync-plan-id 1)).exit_code
    )
  end
  it "shows orphaned status in product list" do
    ex = api_expects(:products, :index, 'index products with orphaned') do |par|
      par['organization_id'] == 1
    end
    ex.returns(index_response([
      {
        'id' => 250,
        'name' => 'RHEL ELS',
        'description' => nil,
        'organization' => { 'name' => 'RedHat' },
        'orphaned' => true,
        'repository_count' => 3,
        'sync_state' => nil
      }
    ]))

    result = run_cmd(%w(product list --organization-id 1))
    assert_equal 0, result.exit_code
    assert_match(/ORPHANED/, result.out)
    assert_match(/RHEL ELS/, result.out)
    assert_match(/\byes\b|\btrue\b/i, result.out)
  end
end
