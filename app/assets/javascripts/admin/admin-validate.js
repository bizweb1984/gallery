$(function() {
  $.validator.setDefaults({
    highlight: function(element) {
      $(element).closest('.form-group').addClass('has-error');
    },
    unhighlight: function(element) {
      $(element).closest('.form-group').removeClass('has-error');
    },
    errorElement: 'span',
    errorClass: 'help-block',
    errorPlacement: function(error, element) {
      if(element.parent('.input-group').length) {
        error.insertAfter(element.parent());
      } else {
        error.insertAfter(element);
      }
    }
  });

  $('#new_contact').validate({
    rules: {
      "contact[first_name]": {
        required: true,
        minlength: 2
      },
      "contact[email]": {
        email: true
      }
    }
  });

  $('#new_provenance').validate({
    rules: {
      "search_contact": {
        required: true
      }
    }
  });

  $('#new_work, #edit_work').validate({
    rules: {
      "work[title]": {
        required: true
      },
      "work[cr_number]": {
        required: true
      }
    }
  });

  $('#work_suggestion_form').validate({
    rules: {
      "work_suggestion[message]": {
        required: true
      }
    }
  });

  $('#new_exhibition, #edit_exhibition').validate({
    rules: {
      "exhibition[exhibition_title]": {
        required: true
      }
    }
  });

  $('#new_venue').validate({
    rules: {
      "venue[venue_name]": {
        required: true
      }
    }
  });

  $('#new_bibliography').validate({
    rules: {
      "bibliography[bibliography_type_id]": {
        required: true
      },
      "bibliography[bibliography]": {
        required: true
      },
      "bibliography[verbose_entry]": {
        required: true
      }
    }
  });

  $('#new_publisher').validate({
    rules: {
      "publisher[publisher_name]": {
        required: true
      }
    }
  });

  $('#edit_archival_photo').validate({
    rules: {
      "archival_photo[title]": {
        required: true
      }
    }
  });

  $('#new_slideshow').validate({
    rules: {
      "slideshow[caption]": {
        required: true
      }
    }
  });

  $('#new_inventory_location, #edit_inventory_location').validate({
    rules: {
      "inventory_location[name]": {
        required: true
      }
    }
  });

  $('#new_inventory, #edit_inventory').validate({
    rules: {
      "search_work": {
        required: true
      },
      "search_inventory_location": {
        required: true
      }
    }
  });
})
