require 'test_helper'

class ContactOrganizationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @account = create(:account)
    @own_organization = create(:organization, account: @account)
    @foreign_organization = create(:organization, account: create(:account))

    sign_in create(:user, account: @account)
  end

  test 'creates a contact with an organization of the same account' do
    assert_difference -> { @own_organization.contacts.count } do
      post_contact(@own_organization.id)
    end
  end

  test 'does not create a contact with an organization of another account' do
    assert_no_difference -> { Contact.count } do
      post_contact(@foreign_organization.id)
    end

    assert_redirected_to new_contact_path
  end

  test 'does not create a contact with an unknown organization' do
    assert_no_difference -> { Contact.count } do
      post_contact(0)
    end

    assert_redirected_to new_contact_path
  end

  test 'does not move a contact to an organization of another account' do
    contact =
      create(:contact, account: @account, organization: @own_organization)

    patch contact_path(contact),
          params: {
            contact: {
              organization_id: @foreign_organization.id,
            },
          }

    assert_redirected_to edit_contact_path(contact)
    assert_equal @own_organization, contact.reload.organization
  end

  private

  def post_contact(organization_id)
    post contacts_path,
         params: {
           contact: {
             first_name: 'Jane',
             last_name: 'Doe',
             organization_id:,
           },
         }
  end
end
